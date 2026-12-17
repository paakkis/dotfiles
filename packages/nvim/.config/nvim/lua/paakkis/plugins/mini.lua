return {
  { -- Collection of various small independent plugins/modules
    'echasnovski/mini.nvim',
    config = function()
      -- Better Around/Inside textobjects
      --
      -- Examples:
      --  - va)  - [V]isually select [A]round [)]paren
      --  - yinq - [Y]ank [I]nside [N]ext [Q]uote
      --  - ci'  - [C]hange [I]nside [']quote
      require('mini.ai').setup { n_lines = 500 }

      -- Add/delete/replace surroundings (brackets, quotes, etc.)
      --
      -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
      -- - sd'   - [S]urround [D]elete [']quotes
      -- - sr)'  - [S]urround [R]eplace [)] [']
      require('mini.surround').setup()

      local statusline = require 'mini.statusline'
      statusline.setup {
        use_icons = vim.g.have_nerd_font,
        content = {
          active = function()
            local mode = statusline.section_mode { trunc_width = 60 }
            local diagnostics = statusline.section_diagnostics { trunc_width = 70 }
            local info = ''
            if not statusline.is_truncated(85) then
              info = ' %y %#EmberAccent#%#EmberBadge# %{&fenc == "" ? &enc : &fenc}[%{&ff}] %#EmberAccent#%#StatusLine# %p%% '
            end
            return ' ' .. mode:upper() .. ' %#EmberAccent#%#StatusLine# %n:%t%m%r %<'
              .. diagnostics .. '%=' .. info .. ' %l/%L : %v %#EmberAccent#'
          end,
        },
      }
    end,
  },
}
-- vim: ts=2 sts=2 sw=2 et
