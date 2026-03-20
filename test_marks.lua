-- test_marks.lua: Simple test file for testing review note marks

local function example_function()
  print("Line 3")
  print("Line 4")
  print("Line 5")
  print("Line 6")
  print("Line 7")
  print("Line 8")
  print("Line 9")
  print("Line 10")
  print("Line 11")
  print("Line 12")
  print("Line 13")
  print("Line 14")
  print("Line 15")
end

local function another_function()
  print("Line 19")
  print("Line 20")
  print("Line 21")
  print("Line 22")
  print("Line 23")
end

-- Test cases to try:
-- 1. Visual select lines 3-7 and add a review note (range mark)
-- 2. Visual select line 10 only and add a review note (single line mark)
-- 3. Normal mode on this file and add a review note (file-level mark at line 1)
-- 4. Visual select lines 19-23 and add a review note (another range)
-- 5. Test :ReviewNoteClear to remove all marks
-- 6. Test :ReviewNoteRestore to restore marks

return {
  test = "This is a test file for review notes marks feature"
}
