# Testing the Marks Feature

## Setup

1. Open Neovim with the plugin loaded:
```bash
nvim --cmd "set rtp+=." test_marks.lua
```

2. Source the plugin setup:
```vim
:lua require('review-notes').setup()
```

## Test Scenarios

### Test 1: Range Mark (Multiple Lines)
1. Open `test_marks.lua`
2. Visual select lines 3-7: `3G` then `V4j`
3. Add review note: `:ReviewNoteAdd`
4. Type: "This is a test range note"
5. Press Enter
6. **Expected**: You should see marks in the gutter:
   - `▶` on line 3 (start)
   - `│` on lines 4, 5, 6 (middle)
   - `└` on line 7 (end)

### Test 2: Single Line Mark
1. Visual select line 10 only: `10G` then `V`
2. Add review note: `:ReviewNoteAdd`
3. Type: "Single line note"
4. Press Enter
5. **Expected**: You should see `▶` mark on line 10

### Test 3: File-Level Mark (No Line Selection)
1. Position cursor anywhere in the file (normal mode)
2. Add review note: `:ReviewNoteAdd`
3. Type: "File-level note"
4. Press Enter
5. **Expected**: You should see `▶` mark on line 1

### Test 4: Another Range
1. Visual select lines 19-23: `19G` then `V4j`
2. Add review note: `:ReviewNoteAdd`
3. Type: "Another range note"
4. Press Enter
5. **Expected**: Marks on lines 19-23 similar to Test 1

### Test 5: Clear All Marks
1. Run: `:ReviewNoteClear`
2. **Expected**: All gutter marks disappear immediately

### Test 6: Restore Marks
1. Run: `:ReviewNoteRestore`
2. **Expected**: All gutter marks reappear

### Test 7: Buffer Switching
1. Add a review note to `test_marks.lua`
2. Open another file: `:e lua/review-notes/init.lua`
3. Return to test file: `:e test_marks.lua`
4. **Expected**: Marks persist and reappear when you return

### Test 8: Multi-Project Scoping
1. Add notes to files in current project
2. Change directory: `:cd /some/other/path`
3. Open a file in the new location
4. **Expected**: No marks visible (different project context)
5. Return to original directory: `:cd -`
6. Open original file
7. **Expected**: Original marks reappear

## Visual Verification

The marks should appear in the left gutter with an orange/yellow color (DiagnosticWarn highlight group).

The design mimics git diff indicators:
- `▶` marks the start
- `│` shows continuation
- `└` marks the end

This creates a visual "block" in the gutter showing the full range of the review note.
