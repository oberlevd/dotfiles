# Niri

Mod — Super/Win.

| Клавиши | Действие |
| --- | --- |
| Mod+Enter | Терминал |
| Mod+D | Запуск приложения |
| Mod+E | Файлы |
| Mod+Shift+C | VS Code |
| Mod+B | Firefox |
| Mod+Q | Закрыть окно |
| Mod+стрелки | Фокус |
| Mod+Shift+стрелки | Перемещение |
| Mod+1…4 | web / code / notes / media |
| Mod+Shift+1…4 | Перенести колонку на стол |
| Mod+PageUp/PageDown | Соседний стол |
| Mod+Shift+PageUp/PageDown | Перенести колонку на соседний стол |
| Mod+R | Ширина колонки |
| Mod+F | Максимальная ширина |
| Mod+Shift+F | Полный экран |
| Mod+C | Центрировать колонку |
| Mod+[ / Mod+] | Объединить/вынести окно |
| Mod+V | История буфера |
| Mod+Shift+V | Удаление, очистка с подтверждением, пауза истории |
| Mod+Ctrl+V | Пауза/возобновление записи |
| Mod+Ctrl+N | Не беспокоить: вкл./выкл. |
| Mod+Shift+N | Закрыть уведомления |
| Print | Снимок области |
| Ctrl+Print | Снимок экрана |
| Alt+Print | Снимок окна |
| Mod+Shift+S | Снимок области → Satty |
| Mod+L | Блокировка |
| Mod+Shift+E | Выход |
| Mod+Shift+/ | Справка |
| Alt+Shift | Раскладка |

После выбора записи: Ctrl+V; в терминале Ctrl+Shift+V.
Satty: Ctrl+C — копировать, Ctrl+S — сохранить.
Обои: `system/niri/wallpaper/wallpaper.png`.

## Команды

```bash
niri-clipboard delete
niri-clipboard clear
niri-clipboard toggle
makoctl mode
makoctl history
makoctl restore
```

## После слияния

```bash
cd ~/dotfiles
git pull --ff-only
just install
```

Выйти из Niri и войти снова.
