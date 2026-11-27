return {
    'sainnhe/gruvbox-material',
    lazy = false,
    priority = 1000,
    config = function()
        local function apply_diff_colors()
            -- Soft diff backgrounds; keep syntax highlighting readable.
            vim.api.nvim_set_hl(0, 'DiffAdd', { bg = '#33443b' })
            vim.api.nvim_set_hl(0, 'DiffDelete', { bg = '#503b3b' })
            vim.api.nvim_set_hl(0, 'DiffChange', { bg = '#314753' })
            vim.api.nvim_set_hl(0, 'DiffText', { bg = '#405d7e' })
        end

        vim.api.nvim_create_autocmd('ColorScheme', {
            group = vim.api.nvim_create_augroup('CustomDiffColors', { clear = true }),
            callback = apply_diff_colors,
        })

        vim.g.gruvbox_material_enable_italic = true
        vim.cmd.colorscheme('gruvbox-material')
    end
}
