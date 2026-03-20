" review-notes.vim: Plugin command definitions

" Prevent loading twice
if exists('g:loaded_review_notes')
  finish
endif
let g:loaded_review_notes = 1

" Add a review note for visual selection or current file
" <line1>, <line2> are the range; <range> is 0 if no range provided
command! -range ReviewNoteAdd lua require('review-notes').add_review_note(<range>, <line1>, <line2>)

" Show the review buffer
command! ReviewNoteShow lua require('review-notes').show_reviews()

" Clear all review notes
command! ReviewNoteClear lua require('review-notes').clear_reviews()

" Restore last cleared reviews
command! ReviewNoteRestore lua require('review-notes').restore_reviews()

" Copy reviews to clipboard
command! ReviewNoteCopy lua require('review-notes').copy_reviews()
