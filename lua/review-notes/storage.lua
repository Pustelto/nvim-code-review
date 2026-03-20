-- storage.lua: Manages in-memory storage of review notes (per-project)

local M = {}

-- Store reviews per project (keyed by project root path)
-- Structure: { [project_root] = { reviews = {}, last_cleared = nil } }
M.projects = {}
M.current_project = nil

-- Set the current project root
function M.set_project(project_root)
  M.current_project = project_root

  -- Initialize project storage if it doesn't exist
  if not M.projects[project_root] then
    M.projects[project_root] = {
      reviews = {},
      last_cleared = nil,
    }
  end
end

-- Get the current project's review storage
local function get_current_storage()
  if not M.current_project then
    error("No project set. Call set_project() first.")
  end

  return M.projects[M.current_project]
end

-- Add a new review note
-- @param filepath: relative path to file
-- @param line_start: starting line number (or nil for no line range)
-- @param line_end: ending line number (or nil for no line range)
-- @param note: review comment text
function M.add(filepath, line_start, line_end, note)
  local storage = get_current_storage()
  table.insert(storage.reviews, {
    filepath = filepath,
    line_start = line_start,
    line_end = line_end,
    note = note,
  })
end

-- Get all reviews for current project
function M.get_all()
  local storage = get_current_storage()
  return storage.reviews
end

-- Get current project root
function M.get_current_project()
  return M.current_project
end

-- Clear all reviews for current project (with backup for restore)
function M.clear()
  local storage = get_current_storage()
  storage.last_cleared = vim.deepcopy(storage.reviews)
  storage.reviews = {}
end

-- Restore last cleared reviews for current project
function M.restore()
  local storage = get_current_storage()
  if storage.last_cleared then
    storage.reviews = vim.deepcopy(storage.last_cleared)
    storage.last_cleared = nil
    return true
  end
  return false
end

-- Format reviews as markdown-style text for current project
function M.format()
  local storage = get_current_storage()
  local lines = {}

  if #storage.reviews == 0 then
    return { "No review notes yet. Use :ReviewNoteAdd in visual mode to add notes." }
  end

  for _, review in ipairs(storage.reviews) do
    local header

    -- Format line range
    if review.line_start and review.line_end then
      if review.line_start == review.line_end then
        -- Single line: "- path/to/file.lua (line: 15)"
        header = string.format("- %s (line: %d)", review.filepath, review.line_start)
      else
        -- Range: "- path/to/file.lua (lines: 15-23)"
        header = string.format("- %s (lines: %d-%d)", review.filepath, review.line_start, review.line_end)
      end
    else
      -- No line range (normal mode): "- path/to/file.lua"
      header = string.format("- %s", review.filepath)
    end

    table.insert(lines, header)

    -- Indent the note by 2 spaces
    for note_line in review.note:gmatch("[^\r\n]+") do
      table.insert(lines, "  " .. note_line)
    end

    table.insert(lines, "")  -- Empty line between reviews
  end

  return lines
end

return M
