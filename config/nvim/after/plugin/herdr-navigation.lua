-- Inside Herdr, handle Ctrl+h/j/k/l forwarded by bin/herdr-navigate.
local pane = vim.env.HERDR_PANE_ID
if not pane or pane == '' then
    return
end

for key, direction in pairs({ h = 'left', j = 'down', k = 'up', l = 'right' }) do
    vim.keymap.set('n', '<C-' .. key .. '>', function()
        local window = vim.api.nvim_get_current_win()
        vim.cmd.wincmd(key)
        -- At the edge of the split layout, wincmd leaves focus unchanged.
        -- Ask Herdr to move to the next pane in the same direction.
        if vim.api.nvim_get_current_win() == window then
            vim.system({ 'herdr', 'pane', 'focus', '--pane', pane, '--direction', direction })
        end
    end, { desc = 'Move ' .. direction .. ' across Neovim and Herdr' })
end
