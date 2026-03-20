# Gutter Marks Feature - Implementation Summary

## Overview

Added visual gutter marks (signs) to show which lines have review notes. The marks appear in the left gutter of source files, similar to git diff indicators.

## Changes Made

### New Files

1. **lua/review-notes/marks.lua** (147 lines)
   - New module for managing gutter signs
   - Defines three sign types: ReviewNoteStart (▶), ReviewNoteMid (│), ReviewNoteEnd (└)
   - Handles sign placement for single lines, ranges, and file-level notes
   - Manages per-project sign state
   - Auto-places signs when buffers are loaded

### Modified Files

2. **lua/review-notes/init.lua**
   - Added `require('review-notes.marks')` import
   - Integrated marks.refresh() calls after storage operations
   - Added marks.clear_all() to clear_reviews()
   - Added marks refresh to restore_reviews()
   - Enhanced setup() to initialize marks and create BufEnter autocommand
   - BufEnter autocommand ensures marks appear even on late-loaded buffers

3. **lua/review-notes/storage.lua**
   - Added `get_current_project()` function to expose project root
   - Required for marks module to construct absolute paths

4. **CLAUDE.md**
   - Updated module count from 4 to 5
   - Added marks.lua to module structure section
   - Added "Visual Marks System" section with behavior documentation
   - Updated module dependency hierarchy
   - Added "Sign (Gutter Mark) System" section with implementation details
   - Updated persistence documentation
   - Updated future enhancement areas

5. **README.md**
   - Added "Visual gutter marks" to features list
   - Added "Visual Gutter Marks" section with examples
   - Updated tips section to mention mark behavior

### Test Files

6. **test_marks.lua** (38 lines)
   - Simple test file with numbered lines for testing different scenarios
   - Includes instructions for testing ranges, single lines, and file-level notes

7. **TESTING.md** (86 lines)
   - Comprehensive test plan with 8 test scenarios
   - Step-by-step instructions for manual testing
   - Expected results for each test case

## Technical Details

### Sign Types

Three sign types create a visual "block" in the gutter:

```
▶  First line or single line (ReviewNoteStart)
│  Middle lines of range (ReviewNoteMid)
└  Last line of range (ReviewNoteEnd)
```

All signs use `DiagnosticWarn` highlight group for orange/yellow color.

### Sign ID System

- Base ID: `5000 + (review_index * 100)`
- Range signs use fractional IDs: `base_id + (line_offset * 0.001)`
- All signs belong to group `'ReviewNotes'` for bulk operations

### Lifecycle Management

1. **Addition**: When note is added, marks.refresh() is called
2. **Clearing**: marks.clear_all() removes all signs via vim.fn.sign_unplace()
3. **Restoration**: marks.refresh() re-places all signs
4. **Buffer switching**: BufEnter autocommand re-places signs for current buffer
5. **Project switching**: Marks automatically sync with project context

### Critical Implementation Details

1. **Buffer Loading**: Signs can only be placed on loaded buffers
   - If buffer not loaded (bufnr == -1), skip placement
   - BufEnter autocommand handles delayed placement

2. **Path Handling**:
   - Storage uses relative paths
   - Marks module converts to absolute paths: `project_root .. '/' .. relative_path`
   - Required for vim.fn.bufnr() to find correct buffer

3. **Sign Unplacement**:
   - `vim.fn.sign_unplace(group)` removes all signs in group
   - `vim.fn.sign_unplace(group, {buffer = bufnr})` removes from specific buffer
   - Used strategically to avoid duplicates

## User Experience

- **Visual feedback**: Users immediately see which lines have notes
- **Git-like appearance**: Familiar pattern for developers
- **Non-intrusive**: Uses existing gutter space
- **Automatic**: No manual action needed
- **Synchronized**: Always reflects current storage state

## Integration Points

The marks system integrates at these points in the workflow:

1. After adding a note (init.lua:84)
2. After clearing notes (init.lua:117)
3. After restoring notes (init.lua:129)
4. On buffer enter (init.lua:152-163)

## Future Enhancement Ideas

- Customizable sign characters
- Multiple highlight groups for different severities
- Click-to-jump from mark to Review Notes buffer
- Hover tooltips showing note preview
- Different mark styles for different note categories
