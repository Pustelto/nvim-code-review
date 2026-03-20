-- input.lua: Manages floating input window for review notes

local M = {}

-- Create and show a floating input window
-- @param on_submit: callback function(text) when user submits
function M.show(on_submit)
  -- Create a scratch buffer
  local buf = vim.api.nvim_create_buf(false, true)

  -- Buffer settings
  vim.api.nvim_buf_set_option(buf, 'bufhidden', 'wipe')
  vim.api.nvim_buf_set_option(buf, 'filetype', 'markdown')

  -- Calculate window size and position
  local width = 60
  local height = 5
  local ui = vim.api.nvim_list_uis()[1]
  local win_width = ui.width
  local win_height = ui.height

  local col = math.floor((win_width - width) / 2)
  local row = math.floor((win_height - height) / 2)

  -- Window options
  local opts = {
    relative = 'editor',
    width = width,
    height = height,
    col = col,
    row = row,
    style = 'minimal',
    border = 'rounded',
    title = ' Review Note ',
    title_pos = 'center',
  }

  -- Create the window
  local win = vim.api.nvim_open_win(buf, true, opts)

  -- Window settings
  vim.api.nvim_win_set_option(win, 'winblend', 0)

  -- Add placeholder text
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
    'Enter your review note...',
    '',
    'Press <CR> to submit, <Esc> to cancel',
  })

  -- Start insert mode on first line
  vim.cmd('startinsert')

  -- Submit handler
  local function submit()
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

    -- Filter out the placeholder text if still present
    local text_lines = {}
    for _, line in ipairs(lines) do
      if line ~= 'Enter your review note...' and line ~= 'Press <CR> to submit, <Esc> to cancel' then
        table.insert(text_lines, line)
      end
    end

    local text = table.concat(text_lines, '\n'):gsub('^%s*(.-)%s*$', '%1')  -- Trim whitespace

    -- Close window
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end

    -- Call callback with the text
    if text and text ~= '' then
      on_submit(text)
    end
  end

  -- Cancel handler
  local function cancel()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end

  -- Key mappings
  local opts_map = { noremap = true, silent = true, buffer = buf }

  vim.keymap.set('n', '<CR>', submit, opts_map)
  vim.keymap.set('i', '<CR>', function()
    vim.cmd('stopinsert')
    submit()
  end, opts_map)
  vim.keymap.set({ 'n', 'i' }, '<Esc>', function()
    vim.cmd('stopinsert')
    cancel()
  end, opts_map)

  -- Auto-clear placeholder on first edit
  local cleared_placeholder = false
  vim.api.nvim_create_autocmd('TextChangedI', {
    buffer = buf,
    callback = function()
      if not cleared_placeholder then
        cleared_placeholder = true
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { '' })
        vim.api.nvim_win_set_cursor(win, { 1, 0 })
      end
    end,
  })
end

return M
