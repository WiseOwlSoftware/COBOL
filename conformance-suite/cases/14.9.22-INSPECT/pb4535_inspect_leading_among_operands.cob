*>--- conformance-case
*> id: pb4535_inspect_leading_among_operands
*> rules: [GR-14.9.22.4-8, GR-14.9.22.4-9, GR-14.9.22.4-12, GR-14.9.22.4-17, 2014-GR-14.9.21.3-8, 2014-GR-14.9.21.3-9,
*>    2014-GR-14.9.21.3-12, 2014-GR-14.9.21.3-17]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4535, PB4613. Fails on the fault that record is of: INSPECT with LEADING among several operands: wrong counts
*> and replacements (operands evaluated pass by pass).
*> First INSPECT: positions 1 and 2 match LEADING "A" (C1 = 2); position 3 is the "B", outside the CHARACTERS operand's
*> region; positions 4 and 5 are also outside it, and LEADING no longer matches. C2 = 0. Second INSPECT: the LEADING
*> operand's region (BEFORE INITIAL "B") is positions 1 to 4, so its first eligible comparison cycle is the one at position
*> 1. In that cycle the FIRST "A" operand is considered first and matches (x), so the cycle ends without comparing LEADING.
*> The first occurrence LEADING encounters is at position 2, not at position 1 where comparison began in its first eligible
*> cycle, so it matches nothing and positions 2 to 4 stay "A". The rules are in the 2014 edition.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4535FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T PIC X(5) VALUE "AABCD".
01 C1 PIC 9 VALUE 0.
01 C2 PIC 9 VALUE 0.
01 U PIC X(5) VALUE "AAAAB".
PROCEDURE DIVISION.
    INSPECT T TALLYING C1 FOR LEADING "A"
        C2 FOR CHARACTERS BEFORE INITIAL "B"
    DISPLAY "LEADING " C1 " CHARACTERS " C2
    INSPECT U REPLACING FIRST "A" BY "x"
        LEADING "A" BY "0" BEFORE INITIAL "B"
    DISPLAY "REPLACED " U
    STOP RUN.
