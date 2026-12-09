*>--- conformance-case
*> id: pb6749_wide_nested_call_past_the_wide_form_below_2002
*> rules: [RV-15.61.4-2]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6749 review R1-1 - the negative of pb6749_wide_nested_call_past_the_wide_form. The wide form's 77 digits exist
      *> because COBOL-2002 allows fixed-point items of 19 through 31 digits; COBOL-85 limits a numeric item: "The number of digit
      *> positions that can be described by the PICTURE character-string must range from 1 to 18 inclusive" (§1985:VI.5.9.4 GR3a,
      *> cite.py: OK), so a PICTURE of 31 digits is refused by code COBOL0802 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6749WM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(31) VALUE 9999999999999999999999999999999.
       01 R  PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION REM (
               FUNCTION MEDIAN (FUNCTION ABS (A * A), 3), 1000)
           DISPLAY R
           STOP RUN.
