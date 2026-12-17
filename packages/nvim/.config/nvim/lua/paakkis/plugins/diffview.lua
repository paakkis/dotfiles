return {
  'sindrets/diffview.nvim',
  pin = true,
  cmd = { 'DiffviewOpen', 'DiffviewFileHistory' },
  keys = {
    { '<leader>gd', '<cmd>DiffviewOpen<cr>', desc = 'Git diff' },
    { '<leader>gq', '<cmd>DiffviewClose<cr>', desc = 'Close Git diff' },
    { '<leader>gh', '<cmd>DiffviewFileHistory %<cr>', desc = 'Git file history' },
    { '<leader>gH', '<cmd>DiffviewFileHistory<cr>', desc = 'Git repository history' },
    { '<leader>gm', '<cmd>DiffviewOpen origin/main...HEAD<cr>', desc = 'Git branch diff against main' },
  },
  opts = {
    view = {
      merge_tool = { layout = 'diff3_mixed', disable_diagnostics = true },
    },
  },
}
