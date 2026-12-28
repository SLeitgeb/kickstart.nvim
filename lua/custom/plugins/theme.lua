local function reload_theme()
  local bg = vim.o.background
  local opts = {
    style = 'deep',
    toggle_style_key = '<leader>ts',
    toggle_style_list = { 'deep', 'light' },
  }
  if bg == "light" then
    opts.style = 'light'
  end
  local onedark = require 'onedark'
  onedark.setup(opts)
  onedark.load()
  vim.cmd.hi 'MatchParen guifg=NONE guibg=#CCCCCC gui=bold,underline'
  vim.cmd.hi 'Cursor2 guifg=NONE guibg=#888888'
  vim.cmd.hi 'lCursor2 guifg=NONE guibg=#888888'
  vim.o.guicursor = 'n-v-c:block-Cursor2/lCursor2,i-ci-ve:ver25-Cursor2/lCursor2,r-cr:hor20,o:hor50'
  require('ibl').setup()
end

local augroup = vim.api.nvim_create_augroup("DarkmanIntegration", { clear = true })

vim.api.nvim_create_autocmd("OptionSet", {
  pattern = "background",
  group = augroup,
  callback = reload_theme,
})

-- Nvim's built-in OSC 11 background detection re-queries the terminal on
-- resume (e.g. after <C-z>/fg) and overwrites 'background' with the
-- terminal's own bg color, clobbering darkman's setting. It only disables
-- itself when 'background' is set before VimEnter with a real script SID,
-- which never happens here (darkman sets it after startup, and Lua sets are
-- tagged SID_LUA). Remove its TermResponse handler instead.
vim.api.nvim_create_autocmd("VimEnter", {
  group = augroup,
  callback = function()
    local ok, autocmds = pcall(vim.api.nvim_get_autocmds, { group = 'nvim.tty', event = 'TermResponse' })
    if not ok then return end
    for _, au in ipairs(autocmds) do
      if (au.desc or ''):find("background") then
        vim.api.nvim_del_autocmd(au.id)
      end
    end
  end,
})

return {
  {
    -- Theme inspired by Atom
    'navarasu/onedark.nvim',
    dependencies = {
      'nvim-lualine/lualine.nvim'
    },
    lazy = false,
    priority = 1000,
    config = function()
      reload_theme()
    end,
  },

  -- {
  --   'folke/tokyonight.nvim',
  --   lazy = false,
  --   priority = 1000,
  --   config = function()
  --     require('tokyonight').setup({
  --       day_brightness = 0.3,
  --     })
  --     vim.cmd.colorscheme('tokyonight-day')
  --   end,
  -- },

  {
    -- Set lualine as statusline
    'nvim-lualine/lualine.nvim',
    -- See `:help lualine.txt`
    opts = {
      options = {
        icons_enabled = false,
        -- theme = 'tokyonight',
        theme = 'onedark',
        component_separators = '|',
        section_separators = '',
      },
    },
  },

  {
    -- Add indentation guides even on blank lines
    'lukas-reineke/indent-blankline.nvim',
    -- Enable `lukas-reineke/indent-blankline.nvim`
    -- See `:help ibl`
    main = 'ibl',
    opts = {},
  },

  {
    '4e554c4c/darkman.nvim',
    build = 'go build -o bin/darkman.nvim',
    config = function()
      require 'darkman'.setup({
        change_background = true,
        send_user_event = true,
        -- change_background = true,
        -- send_user_event = false,
        -- colorscheme = { dark = 'tokyonight-moon', light = 'tokyonight-day' },
      })
      require 'onedark'.load()
    end,
  }
}
