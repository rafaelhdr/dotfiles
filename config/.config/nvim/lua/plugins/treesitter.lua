return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- main branch does not support lazy-loading
    build = ":TSUpdate",
    config = function()
        local langs = { "lua", "javascript", "python", "markdown", "markdown_inline", "yaml" }
        require("nvim-treesitter").install(langs)
        vim.api.nvim_create_autocmd("FileType", {
            pattern = langs,
            callback = function()
                -- parser may be missing: install() is async, or tree-sitter-cli is absent
                if pcall(vim.treesitter.start) then
                    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end,
        })
    end,
}
