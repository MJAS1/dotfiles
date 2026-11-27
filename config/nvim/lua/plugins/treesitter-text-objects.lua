return {
  'nvim-treesitter/nvim-treesitter-textobjects',
  branch = 'main',
  lazy = false,
  dependencies = { 'nvim-treesitter/nvim-treesitter' },
  config = function()
    local mappings = {
      select = {
        lookahead = true,

        keymaps = {
          ['a='] = { query = '@assignment.outer', desc = 'Select outer part of an assignment' },
          ['i='] = { query = '@assignment.inner', desc = 'Select inner part of an assignment' },
          ['l='] = { query = '@assignment.lhs', desc = 'Select left hand side of an assignment' },
          ['r='] = { query = '@assignment.rhs', desc = 'Select right hand side of an assignment' },

          ['a:'] = { query = '@property.outer', desc = 'Select outer part of an object property' },
          ['i:'] = { query = '@property.inner', desc = 'Select inner part of an object property' },
          ['l:'] = { query = '@property.lhs', desc = 'Select left part of an object property' },
          ['r:'] = { query = '@property.rhs', desc = 'Select right part of an object property' },

          ['aa'] = { query = '@parameter.outer', desc = 'Select outer part of a parameter/argument' },
          ['ia'] = { query = '@parameter.inner', desc = 'Select inner part of a parameter/argument' },

          ['ai'] = { query = '@conditional.outer', desc = 'Select outer part of a conditional' },
          ['ii'] = { query = '@conditional.inner', desc = 'Select inner part of a conditional' },

          ['al'] = { query = '@loop.outer', desc = 'Select outer part of a loop' },
          ['il'] = { query = '@loop.inner', desc = 'Select inner part of a loop' },

          ['af'] = { query = '@call.outer', desc = 'Select outer part of a function call' },
          ['if'] = { query = '@call.inner', desc = 'Select inner part of a function call' },

          ['am'] = { query = '@function.outer', desc = 'Select outer part of a method/function definition' },
          ['im'] = { query = '@function.inner', desc = 'Select inner part of a method/function definition' },

          ['ac'] = { query = '@class.outer', desc = 'Select outer part of a class' },
          ['ic'] = { query = '@class.inner', desc = 'Select inner part of a class' },
        },
      },
      swap = {
        swap_next = {
          ['<leader>na'] = '@parameter.inner',
          ['<leader>n:'] = '@property.outer',
          ['<leader>nm'] = '@function.outer',
        },
        swap_previous = {
          ['<leader>pa'] = '@parameter.inner',
          ['<leader>p:'] = '@property.outer',
          ['<leader>pm'] = '@function.outer',
        },
      },
      move = {
        set_jumps = true,
        goto_next_start = {
          [']f'] = { query = '@call.outer', desc = 'Next function call start' },
          [']m'] = { query = '@function.outer', desc = 'Next method/function def start' },
          [']c'] = { query = '@class.outer', desc = 'Next class start' },
          [']i'] = { query = '@conditional.outer', desc = 'Next conditional start' },
          [']l'] = { query = '@loop.outer', desc = 'Next loop start' },

          [']s'] = { query = '@local.scope', query_group = 'locals', desc = 'Next scope' },
          [']z'] = { query = '@fold', query_group = 'folds', desc = 'Next fold' },
        },
        goto_next_end = {
          [']F'] = { query = '@call.outer', desc = 'Next function call end' },
          [']M'] = { query = '@function.outer', desc = 'Next method/function def end' },
          [']C'] = { query = '@class.outer', desc = 'Next class end' },
          [']I'] = { query = '@conditional.outer', desc = 'Next conditional end' },
          [']L'] = { query = '@loop.outer', desc = 'Next loop end' },
        },
        goto_previous_start = {
          ['[f'] = { query = '@call.outer', desc = 'Prev function call start' },
          ['[m'] = { query = '@function.outer', desc = 'Prev method/function def start' },
          ['[c'] = { query = '@class.outer', desc = 'Prev class start' },
          ['[i'] = { query = '@conditional.outer', desc = 'Prev conditional start' },
          ['[l'] = { query = '@loop.outer', desc = 'Prev loop start' },
        },
        goto_previous_end = {
          ['[F'] = { query = '@call.outer', desc = 'Prev function call end' },
          ['[M'] = { query = '@function.outer', desc = 'Prev method/function def end' },
          ['[C'] = { query = '@class.outer', desc = 'Prev class end' },
          ['[I'] = { query = '@conditional.outer', desc = 'Prev conditional end' },
          ['[L'] = { query = '@loop.outer', desc = 'Prev loop end' },
        },
      },
    }

    require('nvim-treesitter-textobjects').setup({
      select = { lookahead = mappings.select.lookahead },
      move = { set_jumps = mappings.move.set_jumps },
    })

    for lhs, mapping in pairs(mappings.select.keymaps) do
      vim.keymap.set({ 'x', 'o' }, lhs, function()
        require('nvim-treesitter-textobjects.select').select_textobject(mapping.query, 'textobjects')
      end, { desc = mapping.desc })
    end

    for _, action in ipairs({ 'swap_next', 'swap_previous' }) do
      for lhs, query in pairs(mappings.swap[action]) do
        vim.keymap.set('n', lhs, function()
          require('nvim-treesitter-textobjects.swap')[action](query)
        end)
      end
    end

    local function navigate_diff(lhs)
      local lib = package.loaded['diffview.lib']
      local view = lib and lib.get_current_view()
      if view then
        local layout = view.cur_layout
        if layout and layout.name == 'diff1_inline' then
          local actions = require('diffview.actions')
          local jump = lhs == ']c' and actions.next_inline_hunk or actions.prev_inline_hunk
          for _ = 1, vim.v.count1 do jump() end
        elseif vim.wo.diff then
          vim.cmd.normal({ vim.v.count1 .. lhs, bang = true })
        elseif layout then
          -- The file panel isn't a diff window. Move within the displayed file.
          local main = layout:get_main_win()
          if main and main:is_valid() and vim.wo[main.id].diff then
            vim.api.nvim_win_call(main.id, function()
              vim.cmd.normal({ vim.v.count1 .. lhs, bang = true })
            end)
          end
        end
        return true
      end
      if vim.wo.diff then
        vim.cmd.normal({ vim.v.count1 .. lhs, bang = true })
        return true
      end
      return false
    end

    for _, action in ipairs({ 'goto_next_start', 'goto_next_end', 'goto_previous_start', 'goto_previous_end' }) do
      for lhs, mapping in pairs(mappings.move[action]) do
        vim.keymap.set({ 'n', 'x', 'o' }, lhs, function()
          if (lhs == ']c' or lhs == '[c') and navigate_diff(lhs) then return end
          -- Textobjects' movement code cannot handle buffers without a parser.
          if not vim.treesitter.get_parser(0, nil, { error = false }) then return end
          require('nvim-treesitter-textobjects.move')[action](mapping.query, mapping.query_group or 'textobjects')
        end, { desc = mapping.desc })
      end
    end

    local ts_repeat_move = require('nvim-treesitter-textobjects.repeatable_move')

    vim.keymap.set({ 'n', 'x', 'o' }, ';', ts_repeat_move.repeat_last_move)
    vim.keymap.set({ 'n', 'x', 'o' }, ',', ts_repeat_move.repeat_last_move_opposite)

    vim.keymap.set({ 'n', 'x', 'o' }, 'f', ts_repeat_move.builtin_f_expr, { expr = true })
    vim.keymap.set({ 'n', 'x', 'o' }, 'F', ts_repeat_move.builtin_F_expr, { expr = true })
    vim.keymap.set({ 'n', 'x', 'o' }, 't', ts_repeat_move.builtin_t_expr, { expr = true })
    vim.keymap.set({ 'n', 'x', 'o' }, 'T', ts_repeat_move.builtin_T_expr, { expr = true })
  end,
}
