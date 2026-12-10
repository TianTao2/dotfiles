-- Language parsers (for highlighting, and other buffer processing)
return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,
  build = ":TSUpdate",

  config = function()
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("TreesitterHighlight", { clear = true }),

      -- Start treesitter-highlighting
      pattern = "*",
      callback = function(event)
        local treesitter = vim.treesitter
        local lang = treesitter.language.get_lang(event.match)

        -- If parser for filetype not installed, dont run FileType autocmd
        if not lang or not treesitter.language.add(lang) then return end

        -- Else start treesitter highlighting
        vim.treesitter.start(event.buf, lang)

        -- Code folding
        vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
        vim.wo[0][0].foldmethod = "expr"

        -- Treesitter-based indentation
        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end,
    })
  end,
}
