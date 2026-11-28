return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        nix = { "nixfmt" },
        lua = { "stylua" },
        python = { "ruff_format" },
        rust = { "rustfmt" },
        go = { "gofmt" },
      },
      formatters = {
        stylua = {
          prepend_args = {
            "--config-path",
            vim.fn.expand("~/dotfiles/.stylua.toml"),
          },
        },
      },
    },
  },
}
