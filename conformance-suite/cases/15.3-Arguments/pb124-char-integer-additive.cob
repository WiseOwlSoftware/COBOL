*>--- conformance-case
*> id: pb124-char-integer-additive
*> rules: [AR-15.3-6, 2014-AR-15.3-5, 2002-AR-15.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb124-char-scaled-additive: I + 1 always results in an
*> integer, 66 here, the ordinal of A in STANDARD-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AB.
       SPECIAL-NAMES.
           ALPHABET AB IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9(4) VALUE 65.
       01 S PIC 9V9 VALUE 1.5.
       01 RS PIC X(1).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR(I + 1) TO RS *> <<
           DISPLAY "CHAR " RS
           STOP RUN.
