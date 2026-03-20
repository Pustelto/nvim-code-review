-- buffer.lua: Manages the scratch buffer for displaying review notes

local storage = require('review-notes.storage')

local M = {}

-- Buffer handle (persists across show/hide)
local review_buf = nil

-- Get or create the review buffer
local function get_or_create_buffer()
  -- If buffer exists and is valid, reuse it
  if review_buf and vim.api.nvim_buf_is_valid(review_buf) then
    return review_buf
  end

  -- Create new scratch buffer
  review_buf = vim.api.nvim_create_buf(false, true)

  -- Buffer settings
  vim.api.nvim_buf_set_option(review_buf, 'buftype', 'nofile')
  vim.api.nvim_buf_set_option(review_buf, 'bufhidden', 'hide')
  vim.api.nvim_buf_set_option(review_buf, 'swapfile', false)
  vim.api.nvim_buf_set_option(review_buf, 'filetype', 'markdown')
  vim.api.nvim_buf_set_name(review_buf, 'Review Notes')

  -- Make buffer modifiable for initial setup, but read-only for user
  vim.api.nvim_buf_set_option(review_buf, 'modifiable', true)

  return review_buf
end

-- Update buffer contents with current reviews
local function update_buffer_contents(buf)
  vim.api.nvim_buf_set_option(buf, 'modifiable', true)

  local lines = storage.format()
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

  vim.api.nvim_buf_set_option(buf, 'modifiable', false)
end

-- Show the review buffer in a split
function M.show()
  local buf = get_or_create_buffer()
  update_buffer_contents(buf)

  -- Check if buffer is already visible in a window
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_buf(win) == buf then
      -- Buffer already visible, just focus it
      vim.api.nvim_set_current_win(win)
      return
    end
  end

  -- Open in a vertical split on the right
  vim.cmd('rightbelow vsplit')
  vim.api.nvim_win_set_buf(0, buf)
end

-- Copy buffer contents to clipboard
function M.copy_to_clipboard()
  local lines = storage.format()
  local text = table.concat(lines, '\n')

  -- Copy to system clipboard (+ register) and unnamed register
  vim.fn.setreg('+', text)
  vim.fn.setreg('"', text)

  vim.notify('Review notes copied to clipboard!', vim.log.levels.INFO)
end

-- Refresh buffer if it's currently visible
function M.refresh()
  if review_buf and vim.api.nvim_buf_is_valid(review_buf) then
    update_buffer_contents(review_buf)
  end
end

return M
