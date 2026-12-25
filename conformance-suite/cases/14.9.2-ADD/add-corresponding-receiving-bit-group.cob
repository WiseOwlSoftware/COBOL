*>--- conformance-case
*> id: add-corresponding-receiving-bit-group
*> rules: [2002-SR-14.8.2.2-6, 2014-SR-14.9.2.2-6, SR-14.9.2.3-6]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: add_corresponding_no_bit_groups
*> source-format: free
*>---
*> §2023:14.9.2.3 SR6 (§2014:14.9.2.2 SR6, §2002:14.8.2.2 SR6): identifier-4 and identifier-5 shall be
*> alphanumeric, national or strongly-typed group items (from 2014 also variable-length groups) "and shall not be
*> described with level-number 66." A bit group is not one of them. Here identifier-5 alone
*> is a bit group. The program that has the statement is not called. Fails if only identifier-4 is checked.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACNBGM.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM ACNBGM.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACNBGS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1 GROUP-USAGE BIT.
   05 P PIC 1(4).
01 G2 GROUP-USAGE BIT.
   05 P PIC 1(4).
01 G3.
   05 P PIC 9(4) VALUE 1.
01 G4.
   05 P PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
P1.
    ADD CORRESPONDING G3 TO G2. *> <<
    GOBACK.
END PROGRAM ACNBGS.
