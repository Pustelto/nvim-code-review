# Quick Start - Testing Gutter Marks

## 1. Load the Plugin

```bash
cd /Users/tomas.pustelnik/Developer/nvim-agent-review
nvim --cmd "set rtp+=." test_marks.lua
```

## 2. Initialize the Plugin

In Neovim:
```vim
:lua require('review-notes').setup()
```

## 3. Add Your First Review Note with Gutter Marks

### Test a Range (lines 3-7)

1. Position cursor on line 3: `3G`
2. Visual select lines 3-7: `V4j`
3. Add review note: `:ReviewNoteAdd`
4. Type: `This is a test range note`
5. Press `Enter`

**Expected Result:**
- You'll see marks in the gutter:
  - `▶` on line 3
  - `│` on lines 4, 5, 6
  - `└` on line 7
- Review buffer opens on the right
- Notification confirms the note was added

### Test a Single Line (line 10)

1. Position cursor on line 10: `10G`
2. Visual select: `V`
3. Add review note: `:ReviewNoteAdd`
4. Type: `Single line note`
5. Press `Enter`

**Expected Result:**
- `▶` mark appears on line 10
- Note added to review buffer

### Test File-Level Note

1. Stay in normal mode (don't select anything)
2. Add review note: `:ReviewNoteAdd`
3. Type: `File-level note`
4. Press `Enter`

**Expected Result:**
- `▶` mark appears on line 1
- Note added to review buffer without line number

## 4. Test Mark Persistence

1. Open another file: `:e lua/review-notes/init.lua`
2. Return to test file: `:e test_marks.lua`

**Expected Result:**
- All marks reappear automatically
- BufEnter autocommand refreshes marks

## 5. Test Clear and Restore

Clear marks:
```vim
:ReviewNoteClear
```

**Expected Result:**
- All gutter marks disappear
- Review buffer shows empty

Restore marks:
```vim
:ReviewNoteRestore
```

**Expected Result:**
- All marks reappear
- Review buffer shows all notes

## 6. Copy to Clipboard

```vim
:ReviewNoteCopy
```

**Expected Result:**
- Notification confirms copy
- Paste into another app to verify

## Visual Reference

After adding notes, your gutter should look like this:

```
  1 ▶ -- test_marks.lua: Simple test file
  2
  3 ▶ local function example_function()
  4 │   print("Line 4")
  5 │   print("Line 5")
  6 │   print("Line 6")
  7 └   print("Line 7")
  8      print("Line 8")
  9      print("Line 9")
 10 ▶   print("Line 10")
 11      print("Line 11")
```

## Troubleshooting

### Marks don't appear
- Ensure you called `require('review-notes').setup()`
- Check if signs are supported: `:echo has('signs')` should return 1
- Try closing and reopening the file

### Marks appear on wrong lines
- This likely indicates a path mismatch
- Check project root: `:lua print(vim.fn.systemlist('git rev-parse --show-toplevel')[1])`
- Verify buffer path: `:lua print(vim.api.nvim_buf_get_name(0))`

### Multiple marks on same line
- This shouldn't happen - report as a bug
- Use `:sign place` to see all signs and their IDs

## Next Steps

See TESTING.md for comprehensive test scenarios.
