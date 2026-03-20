# review-notes.nvim

A lightweight Neovim plugin for collecting code review notes during AI agent code review sessions. Quickly capture file locations, line ranges, and review comments without leaving your editor.

## Features

- **Visual selection workflow**: Select code and add review notes with line ranges
- **Normal mode support**: Add file-level notes without selecting specific lines
- **Visual gutter marks**: See which lines have review notes with colorful indicators (▶, │, └)
- **Smart line formatting**: Single lines show as "(line: 15)", ranges as "(lines: 15-23)"
- **Non-intrusive UI**: Small floating input window keeps your code visible
- **Auto-open buffer**: Review buffer opens automatically after your first note
- **Per-project scoping**: Notes are automatically scoped to each git repository/folder
- **Scratch buffer**: Temporary buffer for viewing all review notes
- **Clipboard integration**: Easy copy/paste to AI coding agents (Claude Code, etc.)
- **Project-aware**: Automatically uses relative paths from git root or working directory

## Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  'yourusername/review-notes.nvim',
  config = function()
    require('review-notes').setup()
  end
}
```

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
  'yourusername/review-notes.nvim',
  config = function()
    require('review-notes').setup()
  end
}
```

### Manual Installation

Clone this repository into your Neovim package path:

```bash
git clone https://github.com/yourusername/review-notes.nvim \
  ~/.local/share/nvim/site/pack/plugins/start/review-notes.nvim
```

## Usage

### Basic Workflow

1. **Select code** in visual mode (V or v), or use in normal mode for file-level notes
2. **Add review note** with `:ReviewNoteAdd`
3. **Type your note** in the floating window
4. **Submit** with `<Enter>` or cancel with `<Esc>`
5. Review buffer auto-opens after first note (right side vertical split)
6. Repeat for all issues found
7. **Copy to clipboard** with `:ReviewNoteCopy`
8. Paste into your AI coding agent

### Commands

| Command | Description |
|---------|-------------|
| `:ReviewNoteAdd` | Add a review note for the current visual selection |
| `:ReviewNoteShow` | Open the review buffer in a vertical split |
| `:ReviewNoteCopy` | Copy all review notes to system clipboard |
| `:ReviewNoteClear` | Clear all review notes (saved for restore) |
| `:ReviewNoteRestore` | Restore the last cleared review notes |

### Recommended Keymaps

Add these to your Neovim configuration:

```lua
-- Visual mode: Add review note for selection (with line range)
vim.keymap.set('v', '<leader>ra', ':ReviewNoteAdd<CR>', { desc = 'Add review note' })

-- Normal mode: Add review note for file (no line range)
vim.keymap.set('n', '<leader>ra', ':ReviewNoteAdd<CR>', { desc = 'Add review note' })

-- Normal mode: Show review buffer
vim.keymap.set('n', '<leader>rs', ':ReviewNoteShow<CR>', { desc = 'Show review notes' })

-- Normal mode: Copy to clipboard
vim.keymap.set('n', '<leader>rc', ':ReviewNoteCopy<CR>', { desc = 'Copy review notes' })

-- Normal mode: Clear all notes
vim.keymap.set('n', '<leader>rC', ':ReviewNoteClear<CR>', { desc = 'Clear review notes' })
```

## Output Format

Review notes are formatted as a simple markdown-style list:

```
- src/components/Button.lua (lines: 10-15)
  Use switch statement instead of multiple if statements

- lib/utils/helpers.lua (line: 45)
  Extract this logic into a separate helper function

- api/routes.lua
  Add error handling for edge cases in this file

- config/settings.lua (lines: 120-125)
  Consider using a configuration object instead
```

**Format rules:**
- Multiple lines: `(lines: 10-15)`
- Single line: `(line: 45)`
- No selection (normal mode): just the file path

This format is designed to be easily readable by AI coding agents like Claude Code.

## Example Session

```vim
" 1. Navigate to a file and review code
" 2. Visual select problematic lines
V5j

" 3. Add review note
:ReviewNoteAdd

" (Floating window appears, type your note)
" Add input validation for user email

" 4. Press Enter to submit
" 5. Continue reviewing...

" 6. When done, view all notes
:ReviewNoteShow

" 7. Copy to clipboard
:ReviewNoteCopy

" 8. Paste into Claude Code or other AI agent
```

## Requirements

- Neovim >= 0.7.0 (for floating windows API)
- Git (optional, for automatic relative path resolution)

## Configuration

### Auto-Clear on Exit (Optional)

By default, review notes persist in memory during your Neovim session. To automatically clear notes when you exit Neovim, add this autocommand to your configuration:

```lua
-- Auto-clear review notes on exit
vim.api.nvim_create_autocmd('VimLeavePre', {
  callback = function()
    require('review-notes').clear_reviews()
  end,
  desc = 'Clear review notes on Neovim exit',
})
```

This ensures you start fresh each time you open Neovim.

## Visual Gutter Marks

When you add review notes, the plugin places visual indicators in the gutter of your source files:

- **▶** marks single lines or the first line of a range
- **│** marks middle lines of a range
- **└** marks the last line of a range

These marks make it easy to see which code has review notes at a glance. The marks appear in an orange/yellow color (using the DiagnosticWarn highlight group) and persist across buffer switches.

### Mark Behavior

- Marks appear immediately when you add a note
- Marks persist when switching between files
- Marks are cleared when you use `:ReviewNoteClear`
- Marks are restored when you use `:ReviewNoteRestore`
- Marks are scoped per project (like the notes themselves)

**Example:**
```
  3 ▶ function example()      -- Review note on lines 3-7
  4 │   print("Line 4")
  5 │   print("Line 5")
  6 │   print("Line 6")
  7 └   print("Line 7")
  8    end
```

## Tips

- Review notes are **scoped per project** (git repository or working directory)
- Gutter marks automatically sync with your review notes
- Switching between projects automatically switches to that project's notes and marks
- Use `:ReviewNoteClear` when starting a new review session (clears both notes and marks)
- The scratch buffer persists across show/hide, so you can keep adding notes
- Review notes are stored in memory only - they won't be accidentally committed
- Close the review buffer normally (`:q` or `:bd`) - notes and marks remain in memory

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

MIT License - see [LICENSE](LICENSE) file for details.

## Credits

Created for streamlining AI-assisted code reviews with tools like Claude Code.
