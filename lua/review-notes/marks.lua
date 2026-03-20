-- marks.lua: Manages gutter signs for review notes

local M = {}

-- Sign group name for review notes
local SIGN_GROUP = 'ReviewNotes'

-- Define sign types
local function define_signs()
  -- Single line or first line of range
  vim.fn.sign_define('ReviewNoteStart', {
    text = '▶',
    texthl = 'DiagnosticWarn',
    linehl = '',
    numhl = 'DiagnosticWarn',
  })

  -- Middle lines of a range
  vim.fn.sign_define('ReviewNoteMid', {
    text = '│',
    texthl = 'DiagnosticWarn',
    linehl = '',
    numhl = '',
  })

  -- Last line of a range
  vim.fn.sign_define('ReviewNoteEnd', {
    text = '└',
    texthl = 'DiagnosticWarn',
    linehl = '',
    numhl = '',
  })
end

-- Initialize signs (call once on plugin load)
function M.setup()
  define_signs()
end

-- Place signs for a single review note in a file
-- @param filepath: absolute path to the file
-- @param line_start: starting line number (or nil)
-- @param line_end: ending line number (or nil)
-- @param id: unique identifier for this review note
local function place_signs_for_review(filepath, line_start, line_end, id)
  -- Get buffer number for the file
  local bufnr = vim.fn.bufnr(filepath)

  -- If buffer doesn't exist, we can't place signs yet
  -- Signs will be placed when buffer is loaded
  if bufnr == -1 then
    return
  end

  -- If no line range specified (file-level note), mark line 1
  if not line_start or not line_end then
    vim.fn.sign_place(id, SIGN_GROUP, 'ReviewNoteStart', bufnr, {
      lnum = 1,
      priority = 10,
    })
    return
  end

  -- Single line
  if line_start == line_end then
    vim.fn.sign_place(id, SIGN_GROUP, 'ReviewNoteStart', bufnr, {
      lnum = line_start,
      priority = 10,
    })
    return
  end

  -- Range: place signs for all lines
  -- First line
  vim.fn.sign_place(id, SIGN_GROUP, 'ReviewNoteStart', bufnr, {
    lnum = line_start,
    priority = 10,
  })

  -- Middle lines
  for line = line_start + 1, line_end - 1 do
    local sign_id = id + (line - line_start)
    vim.fn.sign_place(sign_id, SIGN_GROUP, 'ReviewNoteMid', bufnr, {
      lnum = line,
      priority = 10,
    })
  end

  -- Last line
  local last_sign_id = id + (line_end - line_start)
  vim.fn.sign_place(last_sign_id, SIGN_GROUP, 'ReviewNoteEnd', bufnr, {
    lnum = line_end,
    priority = 10,
  })
end

-- Update all signs for the current project
-- @param reviews: list of review notes from storage
-- @param project_root: current project root path
function M.refresh(reviews, project_root)
  -- Unplace all existing signs in the group
  vim.fn.sign_unplace(SIGN_GROUP)

  -- Place signs for each review
  for i, review in ipairs(reviews) do
    -- Convert relative path to absolute path
    local abs_path = project_root .. '/' .. review.filepath

    -- Use review index as base ID
    local id = 5000 + i * 100  -- Leave room for range signs

    place_signs_for_review(abs_path, review.line_start, review.line_end, id)
  end
end

-- Clear all review note signs
function M.clear_all()
  vim.fn.sign_unplace(SIGN_GROUP)
end

-- Refresh signs for a specific buffer when it's loaded
-- This handles the case where signs couldn't be placed because buffer wasn't loaded yet
-- @param bufnr: buffer number
-- @param reviews: list of review notes
-- @param project_root: current project root path
function M.refresh_buffer(bufnr, reviews, project_root)
  -- Get the absolute path of the buffer
  local buf_path = vim.api.nvim_buf_get_name(bufnr)

  if buf_path == '' then
    return
  end

  -- Clear existing signs for this buffer only
  vim.fn.sign_unplace(SIGN_GROUP, { buffer = bufnr })

  -- Find reviews for this file and place signs
  for i, review in ipairs(reviews) do
    local abs_path = project_root .. '/' .. review.filepath

    if abs_path == buf_path then
      local id = 5000 + i * 100
      place_signs_for_review(abs_path, review.line_start, review.line_end, id)
    end
  end
end

return M
