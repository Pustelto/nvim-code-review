-- init.lua: Main plugin entry point

local storage = require('review-notes.storage')
local input = require('review-notes.input')
local buffer = require('review-notes.buffer')
local marks = require('review-notes.marks')

local M = {}

-- Get the project root directory
local function get_project_root()
  -- Try to find git root
  local git_root = vim.fn.systemlist('git rev-parse --show-toplevel')[1]
  if vim.v.shell_error == 0 and git_root then
    return git_root
  end

  -- Fallback to current working directory
  return vim.fn.getcwd()
end

-- Ensure the current project is set in storage
local function ensure_project_set()
  local root = get_project_root()
  storage.set_project(root)
end

-- Get relative path from project root
local function get_relative_path(filepath)
  local root = get_project_root()
  local abs_path = vim.fn.fnamemodify(filepath, ':p')

  -- Remove trailing slash from root if present
  root = root:gsub('/$', '')

  -- If file is within project, return relative path
  if abs_path:sub(1, #root) == root then
    return abs_path:sub(#root + 2)  -- +2 to skip the leading slash
  end

  -- Otherwise return the full path
  return abs_path
end

-- Add a review note for the current visual selection or file (normal mode)
-- @param range: number of lines in range (0 if called from normal mode)
-- @param line1: first line of range
-- @param line2: last line of range
function M.add_review_note(range, line1, line2)
  ensure_project_set()

  local filepath = vim.fn.expand('%:p')

  if filepath == '' then
    vim.notify('No file open', vim.log.levels.WARN)
    return
  end

  local relative_path = get_relative_path(filepath)

  local start_line, end_line

  -- If range > 0, we were called with a visual selection
  if range and range > 0 then
    start_line = line1
    end_line = line2
  else
    -- Normal mode: no line range
    start_line = nil
    end_line = nil
  end

  -- Check if this will be the first review
  local is_first_review = #storage.get_all() == 0

  -- Show input window
  input.show(function(note)
    -- Add review to storage
    storage.add(relative_path, start_line, end_line, note)

    -- Refresh marks
    local reviews = storage.get_all()
    local project_root = storage.get_current_project()
    marks.refresh(reviews, project_root)

    -- Refresh buffer if visible
    buffer.refresh()

    -- Auto-open buffer after first review
    if is_first_review then
      buffer.show()
    end

    -- Notify user
    if start_line and end_line then
      if start_line == end_line then
        vim.notify(string.format('Review note added for %s (line: %d)', relative_path, start_line), vim.log.levels.INFO)
      else
        vim.notify(string.format('Review note added for %s (lines: %d-%d)', relative_path, start_line, end_line), vim.log.levels.INFO)
      end
    else
      vim.notify(string.format('Review note added for %s', relative_path), vim.log.levels.INFO)
    end
  end)
end

-- Show the review buffer
function M.show_reviews()
  ensure_project_set()
  buffer.show()
end

-- Clear all review notes for current project
function M.clear_reviews()
  ensure_project_set()
  storage.clear()
  marks.clear_all()
  buffer.refresh()
  vim.notify('All review notes cleared', vim.log.levels.INFO)
end

-- Restore last cleared reviews for current project
function M.restore_reviews()
  ensure_project_set()
  if storage.restore() then
    -- Refresh marks
    local reviews = storage.get_all()
    local project_root = storage.get_current_project()
    marks.refresh(reviews, project_root)
    buffer.refresh()
    vim.notify('Review notes restored', vim.log.levels.INFO)
  else
    vim.notify('No reviews to restore', vim.log.levels.WARN)
  end
end

-- Copy reviews to clipboard
function M.copy_reviews()
  ensure_project_set()
  buffer.copy_to_clipboard()
end

-- Setup function (optional for future configuration)
function M.setup(opts)
  opts = opts or {}

  -- Initialize marks (define sign types)
  marks.setup()

  -- Set up autocommand to refresh marks when buffers are loaded
  -- This ensures marks appear even if buffer wasn't loaded when note was added
  vim.api.nvim_create_autocmd('BufEnter', {
    group = vim.api.nvim_create_augroup('ReviewNotesMarks', { clear = true }),
    callback = function(args)
      -- Only refresh if we have a current project set
      local project_root = storage.get_current_project()
      if project_root then
        local reviews = storage.get_all()
        marks.refresh_buffer(args.buf, reviews, project_root)
      end
    end,
    desc = 'Refresh review note marks when entering buffer',
  })

  -- Reserved for future configuration options
end

return M
