"""Behavior tests for clipboard actions and screenshot cancellation.

External desktop commands are mocked; no Wayland session is required.
"""

import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
BASH = os.environ.get("BASH_FOR_TESTS") or (
    r"C:\Program Files\Git\bin\bash.exe" if os.name == "nt" else shutil.which("bash")
)

DRIVER = r'''
import json, os, sys
from pathlib import Path
name, *args = sys.argv[1:]
with open(os.environ["MOCK_LOG"], "a", encoding="utf-8") as log:
    log.write(json.dumps([name, args], ensure_ascii=False) + "\n")
if name == "fuzzel":
    queue = Path(os.environ["MOCK_QUEUE"])
    values = json.loads(queue.read_text(encoding="utf-8"))
    value = values.pop(0)
    queue.write_text(json.dumps(values), encoding="utf-8")
    if value is None:
        sys.exit(1)
    print(value)
elif name == "cliphist":
    if args[0] == "list":
        print("42\tfirst entry\n43\tsecond entry")
    elif args[0] == "decode":
        sys.stdin.read()
        print("decoded", end="")
    elif args[0] in ("delete", "store"):
        Path(os.environ["MOCK_DATA"]).write_text(sys.stdin.read(), encoding="utf-8")
elif name == "wl-copy":
    Path(os.environ["MOCK_DATA"]).write_text(sys.stdin.read(), encoding="utf-8")
elif name == "slurp":
    if os.environ.get("MOCK_CANCEL") == "1":
        sys.exit(1)
    print("0,0 100x100")
elif name == "xdg-user-dir":
    print(os.environ["MOCK_PICTURES"])
elif name == "grim":
    # MSYS may pass a /c/... path through to Python.
    path = args[-1]
    if os.name == "nt" and len(path) > 3 and path[0] == "/" and path[2] == "/":
        path = path[1].upper() + ":" + path[2:]
    Path(path).write_bytes(b"mock screenshot")
'''


@unittest.skipUnless(BASH, "bash is required")
class NiriToolsTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(dir=ROOT)
        self.addCleanup(self.tmp.cleanup)
        self.base = Path(self.tmp.name)
        self.bin = self.base / "bin"
        self.bin.mkdir()
        (self.base / "runtime").mkdir()
        self.queue = self.base / "queue.json"
        self.queue.write_text("[]", encoding="utf-8")
        self.log = self.base / "calls.jsonl"
        self.data = self.base / "data"
        driver = self.bin / "driver.py"
        driver.write_text(DRIVER, encoding="utf-8")
        for name in (
            "fuzzel", "cliphist", "wl-copy", "notify-send", "systemctl",
            "flock", "slurp", "grim", "satty", "xdg-user-dir",
        ):
            path = self.bin / name
            path.write_text(
                '#!/usr/bin/env bash\n'
                'exec python3 "$(dirname "$0")/driver.py" "$(basename "$0")" "$@"\n',
                encoding="utf-8", newline="\n",
            )
            path.chmod(0o755)
        # python3 exists on Linux; Git Bash on Windows commonly exposes python.
        if os.name == "nt":
            for path in self.bin.iterdir():
                if path.name != "driver.py":
                    path.write_text(
                        path.read_text(encoding="utf-8").replace("exec python3 ", "exec python "),
                        encoding="utf-8", newline="\n",
                    )
        self.env = os.environ.copy()
        self.env.update({
            "MOCK_BIN": self.bin.as_posix(),
            "MOCK_LOG": str(self.log),
            "MOCK_QUEUE": str(self.queue),
            "MOCK_DATA": str(self.data),
            "MOCK_PICTURES": "pictures",
            "XDG_RUNTIME_DIR": "runtime",
            "TMPDIR": "runtime",
            "PYTHONUTF8": "1",
        })

    def run_tool(self, name="clipboard/clipboard.sh", *args, selections=(), data=""):
        self.queue.write_text(json.dumps(list(selections)), encoding="utf-8")
        script = ROOT / "system/niri" / name
        result = subprocess.run(
            [BASH, "--noprofile", "--norc", "-c",
             'if command -v cygpath >/dev/null; then '
             'MOCK_BIN="$(cygpath -u "$MOCK_BIN")"; '
             'fi; '
             'export PATH="$MOCK_BIN:$PATH"; exec bash "$@"', "test", script.as_posix(), *args],
            env=self.env, cwd=self.base, input=data, text=True, encoding="utf-8",
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        return result

    def calls(self, command):
        if not self.log.exists():
            return []
        calls = [json.loads(line) for line in self.log.read_text(encoding="utf-8").splitlines()]
        return [args for name, args in calls if name == command]

    def test_select_restores_entry(self):
        self.run_tool(selections=["42\tfirst entry"])
        self.assertEqual(self.data.read_text(encoding="utf-8"), "decoded")

    def test_cancel_does_not_change_clipboard(self):
        self.run_tool(selections=[None])
        self.assertEqual(self.calls("wl-copy"), [])

    def test_delete_uses_selected_record(self):
        self.run_tool("clipboard/clipboard.sh", "delete", selections=["43\tsecond entry"])
        self.assertIn(["delete"], self.calls("cliphist"))
        self.assertEqual(self.data.read_text(encoding="utf-8"), "43\tsecond entry\n")
        self.assertEqual(self.calls("wl-copy"), [])

    def test_clear_cancel_never_wipes(self):
        self.run_tool("clipboard/clipboard.sh", "clear", selections=["Отмена"])
        self.assertNotIn(["wipe"], self.calls("cliphist"))

    def test_clear_requires_exact_confirmation(self):
        self.run_tool("clipboard/clipboard.sh", "clear", selections=["Очистить историю"])
        self.assertIn(["wipe"], self.calls("cliphist"))

    def test_clear_escape_never_wipes(self):
        self.run_tool("clipboard/clipboard.sh", "clear", selections=[None])
        self.assertNotIn(["wipe"], self.calls("cliphist"))

    def test_clear_arbitrary_input_never_wipes(self):
        self.run_tool("clipboard/clipboard.sh", "clear", selections=["yes"])
        self.assertNotIn(["wipe"], self.calls("cliphist"))

    def test_pause_resume_controls_both_watchers(self):
        self.run_tool("clipboard/clipboard.sh", "toggle")
        marker = self.base / "runtime/niri-clipboard/paused"
        self.assertTrue(marker.exists())
        self.assertIn(
            ["--user", "stop", "niri-clipboard-text.service", "niri-clipboard-image.service"],
            self.calls("systemctl"),
        )
        self.run_tool("clipboard/clipboard.sh", "toggle")
        self.assertFalse(marker.exists())
        self.assertIn(
            ["--user", "start", "niri-clipboard-text.service", "niri-clipboard-image.service"],
            self.calls("systemctl"),
        )

    def test_paused_store_drops_data(self):
        marker = self.base / "runtime/niri-clipboard/paused"
        marker.parent.mkdir(parents=True)
        marker.touch()
        self.run_tool("clipboard/store.sh", data="secret")
        self.assertEqual(self.calls("cliphist"), [])

    def test_active_store_records_data(self):
        self.run_tool("clipboard/store.sh", data="hello")
        self.assertIn(["store"], self.calls("cliphist"))
        self.assertEqual(self.data.read_text(encoding="utf-8"), "hello")

    def test_menu_delete(self):
        self.run_tool("clipboard/clipboard.sh", "menu",
                      selections=["Удалить запись", "42\tfirst entry"])
        self.assertIn(["delete"], self.calls("cliphist"))

    def test_screenshot_cancel_does_not_open_editor(self):
        self.env["MOCK_CANCEL"] = "1"
        self.run_tool("screenshots/annotate.sh")
        self.assertEqual(self.calls("grim"), [])
        self.assertEqual(self.calls("satty"), [])

    def test_screenshot_opens_editor_and_removes_temporary_capture(self):
        self.run_tool("screenshots/annotate.sh")
        self.assertEqual(len(self.calls("grim")), 1)
        calls = self.calls("satty")
        self.assertEqual(len(calls), 1)
        args = calls[0]
        self.assertIn("--filename", args)
        self.assertIn("--output-filename", args)
        self.assertIn("--copy-command", args)
        self.assertTrue((self.base / "pictures/Screenshots").is_dir())
        self.assertEqual(list((self.base / "runtime").glob("tmp.*")), [])


if __name__ == "__main__":
    unittest.main()
