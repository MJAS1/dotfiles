local M = {}
local selection

local function select_node(node)
  local sr, sc, er, ec = node:range()
  if sr == er and sc == ec then return end
  if ec == 0 then
    er = er - 1
    ec = #vim.api.nvim_buf_get_lines(0, er, er + 1, true)[1] + 1
  end
  if vim.fn.mode() ~= 'v' then vim.cmd.normal({ 'v', bang = true }) end
  vim.api.nvim_win_set_cursor(0, { sr + 1, sc })
  vim.cmd.normal({ 'o', bang = true })
  local offset = vim.o.selection == 'exclusive' and 0 or 1
  vim.api.nvim_win_set_cursor(0, { er + 1, math.max(ec - offset, 0) })
end

function M.expand()
  local bufnr = vim.api.nvim_get_current_buf()
  local tick = vim.api.nvim_buf_get_changedtick(bufnr)
  local visual = vim.fn.mode() == 'v'
  if not visual or not selection or selection.bufnr ~= bufnr or selection.tick ~= tick then
    local parser = vim.treesitter.get_parser(bufnr, nil, { error = false })
    if not parser then return end
    parser:parse()
    local node = vim.treesitter.get_node({ bufnr = bufnr })
    if not node then return end
    selection = { bufnr = bufnr, tick = tick, nodes = { node } }
  else
    local node = selection.nodes[#selection.nodes]
    local parent = node:parent()
    -- Skip wrapper nodes that would select exactly the same text.
    while parent and vim.deep_equal({ parent:range() }, { node:range() }) do
      parent = parent:parent()
    end
    if parent then table.insert(selection.nodes, parent) end
  end
  select_node(selection.nodes[#selection.nodes])
end

function M.shrink()
  if not selection or selection.bufnr ~= vim.api.nvim_get_current_buf()
    or selection.tick ~= vim.api.nvim_buf_get_changedtick(0) then return end
  if #selection.nodes > 1 then table.remove(selection.nodes) end
  select_node(selection.nodes[#selection.nodes])
end

function M.setup()
  -- Incremental selection was removed from nvim-treesitter's new API.
  vim.keymap.set({ 'n', 'x' }, '<C-space>', M.expand, { desc = 'Expand syntax selection' })
  vim.keymap.set('x', '<BS>', M.shrink, { desc = 'Shrink syntax selection' })
end

return M
