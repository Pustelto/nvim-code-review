# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**review-notes.nvim** is a lightweight Neovim plugin for collecting code review notes during AI agent code review sessions. It allows users to quickly capture file locations, line ranges, and review comments without leaving the editor.

## Technology Stack

- **Language**: Lua (Neovim plugin)
- **Requirements**: Neovim >= 0.7.0 (for floating windows API)
- **Optional**: Git (for automatic relative path resolution)

## Architecture

### Module Structure

The plugin follows a modular architecture with five core modules:

1. **lua/review-notes/init.lua** - Main entry point
   - Orchestrates all modules
   - Handles project root detection (git root or cwd)
   - Implements relative path resolution
   - Provides public API functions (add, show, clear, restore, copy)
   - Auto-opens review buffer after first note
   - Manages BufEnter autocommand for mark refresh

2. **lua/review-notes/storage.lua** - In-memory data storage
   - Per-project scoping: each git repo/folder maintains separate notes
   - Uses `M.projects[project_root]` table for multi-project support
   - Review structure: `{ filepath, line_start, line_end, note }`
   - Provides backup/restore functionality for cleared reviews
   - Formats reviews as markdown-style list for output
   - Exposes current project root for marks module

3. **lua/review-notes/marks.lua** - Gutter sign management
   - Defines three sign types: ReviewNoteStart (▶), ReviewNoteMid (│), ReviewNoteEnd (└)
   - Places signs in gutter to visually indicate reviewed lines
   - Handles single lines, ranges, and file-level marks
   - Refreshes marks when notes are added/cleared/restored
   - Auto-places marks when buffers are loaded (via BufEnter hook)
   - Per-project sign management synchronized with storage

4. **lua/review-notes/input.lua** - Floating input window
   - Creates centered floating window with rounded borders
   - Dimensions: 60x5 characters
   - Auto-clears placeholder text on first edit
   - Key bindings: `<CR>` to submit, `<Esc>` to cancel
   - Handles both normal and insert mode submissions

5. **lua/review-notes/buffer.lua** - Scratch buffer management
   - Persistent scratch buffer that survives show/hide
   - Opens as vertical split on right side
   - Read-only markdown buffer for viewing notes
   - Handles clipboard integration (both + and " registers)
   - Auto-refreshes when new notes are added

### Data Flow

1. User selects code (visual mode) or positions cursor (normal mode)
2. `:ReviewNoteAdd` triggers `add_review_note()` in init.lua
3. Floating input window appears (input.lua)
4. User enters note and presses Enter
5. Note saved to storage (storage.lua) with project scope
6. Marks refreshed in gutter (marks.lua) - signs placed on reviewed lines
7. Buffer auto-opens (first note only) and refreshes (buffer.lua)
8. User repeats for all issues
9. `:ReviewNoteCopy` copies all notes to clipboard

### Visual Marks System

The plugin places visual indicators (signs) in the gutter of source files:

**Sign Types:**
- `▶` (ReviewNoteStart): Marks single lines or first line of range
- `│` (ReviewNoteMid): Marks middle lines of a range
- `└` (ReviewNoteEnd): Marks last line of a range

**Mark Behavior:**
- **Single line selection**: Shows `▶` on that line
- **Range selection (lines 10-15)**: Shows `▶` on line 10, `│` on 11-14, `└` on line 15
- **File-level note (no selection)**: Shows `▶` on line 1
- **Color**: Uses DiagnosticWarn highlight group (typically orange/yellow)

**Lifecycle:**
- Marks are placed immediately when notes are added
- Marks persist across buffer switches (via BufEnter autocommand)
- Marks are cleared immediately when `:ReviewNoteClear` is called
- Marks are restored when `:ReviewNoteRestore` is called
- Marks are scoped per-project (switch projects = switch mark contexts)

### Project Scoping

The plugin automatically detects project boundaries:
- First tries `git rev-parse --show-toplevel`
- Falls back to current working directory (`getcwd()`)
- All notes are scoped per project root path
- Switching between projects automatically switches context

### Line Range Formatting

The plugin uses smart formatting for line ranges:
- Single line: `(line: 15)`
- Multiple lines: `(lines: 15-23)`
- No selection (normal mode): no line annotation

## Commands

All commands are defined in **plugin/review-notes.vim**:

- `:ReviewNoteAdd` - Add review note (supports both visual and normal mode)
- `:ReviewNoteShow` - Show review buffer in vertical split
- `:ReviewNoteCopy` - Copy all notes to clipboard
- `:ReviewNoteClear` - Clear all notes (saved for restore)
- `:ReviewNoteRestore` - Restore last cleared notes

## Testing the Plugin

To test during development:

```bash
# Open Neovim with the plugin loaded from local directory
nvim --cmd "set rtp+=." test_file.lua

# Inside Neovim, test the commands:
:ReviewNoteAdd
:ReviewNoteShow
:ReviewNoteCopy
:ReviewNoteClear
```

For visual selection testing:
```vim
" Select some lines
V5j
" Add a note
:ReviewNoteAdd
```

## Common Development Patterns

### Module Dependencies

Modules follow this dependency hierarchy:
- init.lua → depends on all other modules (storage, input, buffer, marks)
- buffer.lua → depends on storage.lua
- marks.lua → standalone (receives data from init.lua)
- input.lua → standalone (no dependencies)
- storage.lua → standalone (no dependencies)

Always maintain this hierarchy when making changes.

**Important**: The marks module is called from init.lua after storage operations. The pattern is:
1. Modify storage (add/clear/restore)
2. Call `marks.refresh()` or `marks.clear_all()` to sync visual state
3. Refresh buffer display

This ensures marks always reflect the current storage state.

### Buffer API Patterns

The codebase uses modern Neovim API:
- `vim.api.nvim_*` for buffer/window operations
- `vim.fn.*` for Vim functions (system calls, path operations, sign operations)
- `vim.notify()` for user messages
- `vim.keymap.set()` for key mappings

### Sign (Gutter Mark) System

The plugin uses Neovim's sign system (`vim.fn.sign_*` functions):

**Sign Definition Pattern:**
```lua
vim.fn.sign_define('SignName', {
  text = '▶',           -- Character shown in gutter
  texthl = 'HighlightGroup',  -- Highlight group for color
  linehl = '',          -- Optional line highlighting
  numhl = 'HighlightGroup',   -- Optional line number highlighting
})
```

**Sign Placement:**
- Signs are placed per buffer using `vim.fn.sign_place(id, group, name, bufnr, {...})`
- Each review note uses unique IDs: base ID = `5000 + (review_index * 100)`
- Range signs use fractional IDs: `base_id + (line_offset * 0.001)`
- All signs belong to group `'ReviewNotes'` for easy bulk operations

**Sign Lifecycle:**
- `vim.fn.sign_unplace(group)` removes all signs in a group
- `vim.fn.sign_unplace(group, {buffer = bufnr})` removes signs from specific buffer
- Signs automatically disappear when buffer is unloaded
- BufEnter autocommand re-places signs when buffers are loaded

**Critical Detail**: Signs can only be placed on loaded buffers. If `vim.fn.bufnr(filepath)` returns -1, the buffer isn't loaded yet. The BufEnter autocommand handles delayed placement.

### Path Handling

All file paths are converted to relative paths from project root:
```lua
-- Pattern used in init.lua
local abs_path = vim.fn.fnamemodify(filepath, ':p')
-- Compare with project root and strip prefix
```

## Output Format

Review notes are formatted as markdown-style list:
```
- src/components/Button.lua (lines: 10-15)
  Use switch statement instead of multiple if statements

- lib/utils/helpers.lua (line: 45)
  Extract this logic into a separate helper function
```

This format is designed for AI coding agents like Claude Code.

## Important Considerations

### Visual Mode Range Handling

The command definition uses `<range>` to detect visual vs normal mode:
```vim
command! -range ReviewNoteAdd lua require('review-notes').add_review_note(<range>, <line1>, <line2>)
```
- `<range> > 0`: visual mode with line selection
- `<range> == 0`: normal mode (no line range)

### Buffer and Mark Persistence

- Review notes are stored in memory only (never written to disk)
- Gutter marks have the same lifecycle as review notes (in-memory, per-project)
- The scratch buffer persists across show/hide operations
- Each project maintains independent note storage and mark state
- Marks automatically sync when switching projects
- Use `ReviewNoteClear` to start fresh sessions (clears both notes and marks)

### Clipboard Integration

The plugin writes to both registers:
- `+` register: system clipboard
- `"` register: unnamed register
This ensures compatibility across different Neovim configurations.

## Future Enhancement Areas

When adding features, consider:
- Configuration options (currently minimal via `setup()`)
- Customizable sign characters and highlight groups
- Export to different formats (JSON, plaintext, etc.)
- Integration with external review tools
- Persistence options (save notes and marks to file)
- Customizable key bindings
- Review note editing/deletion
- Click-to-jump from Review Notes buffer to marked lines
- Customizable mark colors per severity or category
