return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  -- Make Mason-installed tools available before checking for tree-sitter.
  dependencies = { 'williamboman/mason.nvim' },
  config = function()
    local treesitter = require('nvim-treesitter')
    treesitter.setup({})

    -- Parser installation and highlighting are separate in the new API.
    local parsers = {
      'bash', 'c', 'cpp', 'python', 'rust', 'lua',
      'markdown', 'markdown_inline', 'vim', 'vimdoc',
      'typescript', 'tsx',
    }
    if vim.fn.executable('tree-sitter') == 1 then
      treesitter.install(parsers)
    else
      vim.notify_once('Treesitter parser installation requires tree-sitter CLI >= 0.26.1. Install it, then restart Neovim.', vim.log.levels.WARN)
    end

    local group = vim.api.nvim_create_augroup('TreesitterHighlight', { clear = true })
    local function start_highlighting(bufnr)
      local lang = vim.treesitter.language.get_lang(vim.bo[bufnr].filetype)
      if lang and vim.treesitter.language.add(lang) then
        vim.treesitter.start(bufnr, lang)
      end
    end
    vim.api.nvim_create_autocmd({ 'FileType', 'BufWinEnter' }, {
      group = group,
      callback = function(event) start_highlighting(event.buf) end,
    })

    require('config.treesitter-selection').setup()
  end,
}
