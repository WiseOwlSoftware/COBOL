*>--- conformance-case
*> id: substitute-first-and-last-of-one-pair
*> rules: [FMT-15.87.2]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: substitute-first-and-last-of-one-pair-control
*> source-format: free
*>---
*> §2023:15.87.2: FIRST and LAST are alternatives in one pair of brackets, of which "the syntax element contained within the
*> brackets or one of the alternatives" may be written (§2023:5.2.6.2). The marked line has both before one pair of arguments.
*> Fails if the keywords are read in a loop and the last one counts.
IDENTIFICATION DIVISION.
PROGRAM-ID. SUBBOTH.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X3 PIC X(3) VALUE "ABA".
01 E PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION SUBSTITUTE (X3 FIRST LAST "A" "x") TO E *> <<
    DISPLAY "VALUE " E
    STOP RUN.
