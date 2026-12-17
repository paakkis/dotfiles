return {
  'tpope/vim-fugitive',
  config = function()
    vim.keymap.set('n', '<leader>gs', vim.cmd.Git, { desc = 'Git status (Fugitive)' })

    local Paakkis_Fugitive = vim.api.nvim_create_augroup('Paakkis_Fugitive', {})

    local autocmd = vim.api.nvim_create_autocmd
    autocmd('BufWinEnter', {
      group = Paakkis_Fugitive,
      pattern = '*',
      callback = function()
        if vim.bo.ft ~= 'fugitive' then
          return
        end

        local function map(key, action, desc)
          vim.keymap.set('n', '<leader>g' .. key, action, { buffer = true, desc = desc })
        end

        map('p', function()
          vim.cmd.Git 'push'
        end, 'Push')

        map('P', '<cmd>Git pull --ff-only<CR>', 'Pull (fast-forward only)')
        map('r', '<cmd>Git pull --rebase<CR>', 'Pull with rebase')

        -- NOTE: It allows me to easily set the branch i am pushing and any tracking
        -- needed if i did not set the branch up correctly
        map('t', ':Git push -u origin ', 'Push and set upstream on origin')
        map('c', ':Git add . | Git commit -m ', 'Stage all changes and commit with message')
        vim.keymap.set('n', '<leader>g?', 'g?', { buffer = true, remap = true, desc = 'Show all Fugitive status shortcuts' })
      end,
    })

    vim.keymap.set('n', 'gu', '<cmd>diffget //2<CR>')
    vim.keymap.set('n', 'gh', '<cmd>diffget //3<CR>')
  end,
}
