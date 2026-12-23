*>--- conformance-case
*> id: pb7935-substitute-keyword-before-argument-1
*> rules: [AR-15.3-7, FMT-15.87.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7935 - 15.87.2 prints argument-1 first and the keywords inside
*> the repeated group, before argument-2: FIRST before argument-1 is no form
*> of the function. pb7935_all_subscript_argument_1 has the conforming order.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7935K.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S PIC X(8).
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION SUBSTITUTE(FIRST "aba" "a" "z") TO S
    DISPLAY S
    STOP RUN.
