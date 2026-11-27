local function scroll_with_focus(key)
    local mouse = vim.fn.getmousepos()
    local view = require('diffview.lib').get_current_view()
    if view and view.cur_layout then
        for _, win in ipairs(view.cur_layout.windows) do
            if win.id == mouse.winid and vim.api.nvim_win_is_valid(win.id) then
                vim.api.nvim_set_current_win(win.id)
                break
            end
        end
    end
    -- Replay the original wheel event without remapping, preserving mouse speed
    -- and the independent scrolling of the file panel.
    vim.cmd.normal({ vim.api.nvim_replace_termcodes(key, true, false, true), bang = true })
end

return {
    'dlyongemallo/diffview-plus.nvim',
    version = '*',
    cmd = {
        'DiffviewOpen',
        'DiffviewClose',
        'DiffviewToggle',
        'DiffviewFileHistory',
        'DiffviewDiffFiles',
        'DiffviewFocusFiles',
        'DiffviewToggleFiles',
        'DiffviewRefresh',
        'DiffviewLog',
    },
    opts = {
        enhanced_diff_hl = true,
        keymaps = {
            view = {
                { 'n', '<ScrollWheelUp>', function() scroll_with_focus('<ScrollWheelUp>') end,
                    { desc = 'Scroll diff panes together up' } },
                { 'n', '<ScrollWheelDown>', function() scroll_with_focus('<ScrollWheelDown>') end,
                    { desc = 'Scroll diff panes together down' } },
            },
        },
    },
}
