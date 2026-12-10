-- Current colorscheme
-- Options (
--      zenbones
--      lackluster
--      koda
-- )
return {
  "vague-theme/vague.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    require("vague").setup {
      colors = {
        keyword = "#9EC7FF",
      },
      on_highlights = function(hl, colors)
        for _, group in ipairs { "Statement", "Keyword", "@keyword" } do
          hl[group] = { fg = colors.keyword, bold = true }
        end
      end,
    }
    vim.cmd.colorscheme "vague"
  end,
}
