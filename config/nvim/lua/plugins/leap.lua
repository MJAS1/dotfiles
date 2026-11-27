return {
    url = 'https://codeberg.org/andyg/leap.nvim.git',
    config = function()
        local mappings = {
            { {'n', 'x', 'o'}, 's', '<Plug>(leap-forward)', 'Leap forward' },
            { {'n', 'x', 'o'}, 'S', '<Plug>(leap-backward)', 'Leap backward' },
            { {'x', 'o'}, 'x', '<Plug>(leap-forward-next-to)', 'Leap forward next to' },
            { {'x', 'o'}, 'X', '<Plug>(leap-backward-next-to)', 'Leap backward next to' },
            { {'n', 'x', 'o'}, 'gs', '<Plug>(leap-from-window)', 'Leap from window' },
        }

        for _, mapping in ipairs(mappings) do
            local modes, lhs, rhs, desc = unpack(mapping)
            for _, mode in ipairs(modes) do
                if vim.fn.mapcheck(lhs, mode) == '' then
                    vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
                end
            end
        end
    end
}
