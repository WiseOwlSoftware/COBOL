*>--- conformance-case
*> id: add-corresponding-level-66
*> rules: [2002-SR-14.8.2.2-6, 2014-SR-14.9.2.2-6, SR-14.9.2.3-6]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: add_corresponding_no_level_66
*> source-format: free
*>---
*> §2023:14.9.2.3 SR6 (§2014:14.9.2.2 SR6, §2002:14.8.2.2 SR6): identifier-4 and identifier-5 shall be
*> alphanumeric, national or strongly-typed group items (from 2014 also variable-length groups) "and shall not be
*> described with level-number 66." R renames the group items C and D. The program that has the statement is not
*> called. Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACNL6M.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM ACNL6M.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACNL6S.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   05 A PIC 9(3) VALUE 1.
   05 B PIC 9(3) VALUE 1.
01 G2.
   05 C.
      10 A PIC 9(3) VALUE 1.
   05 D.
      10 B PIC 9(3) VALUE 1.
66 R RENAMES C THRU D.
PROCEDURE DIVISION.
P1.
    ADD CORRESPONDING G1 TO R. *> <<
    GOBACK.
END PROGRAM ACNL6S.
