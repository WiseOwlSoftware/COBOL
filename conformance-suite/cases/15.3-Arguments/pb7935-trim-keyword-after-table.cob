*>--- conformance-case
*> id: pb7935-trim-keyword-after-table
*> rules: [AR-15.3-7, AR-15.3-p8, FMT-15.96.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7935 - E has three elements, so TRIM(E(ALL) LEADING) is
*> TRIM(E(1) E(2) E(3) LEADING) (15.3), and 15.96.2 prints the keyword
*> before the first argument-2. A table of one element is argument-1 alone:
*> pb7935_all_subscript_argument_1.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7935T.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 E PIC X OCCURS 3 TIMES.
01 S PIC X(8).
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION TRIM(E(ALL) LEADING) TO S
    DISPLAY S
    STOP RUN.
