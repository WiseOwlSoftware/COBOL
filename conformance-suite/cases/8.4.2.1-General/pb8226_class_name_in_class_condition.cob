*>--- conformance-case
*> id: pb8226_class_name_in_class_condition
*> rules: [2002-GR-8.4.1-p2, 2014-GR-8.4.1-p2, GR-8.4.2.1-p2]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8226. The control of pb8226-class-name-as-operand: the class-name in a class condition. X is 12.5 and spaces, which
*> are no letters of the class; W is ABC.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8226E.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CLASS LETTERS IS "A" THRU "Z".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(9) VALUE "12.5".
01 S PIC X(9).
01 W PIC X(3) VALUE "ABC".
PROCEDURE DIVISION.
MAIN-P.
    IF X IS LETTERS DISPLAY "X LETTERS" ELSE DISPLAY "X OTHER" END-IF
    IF W IS LETTERS DISPLAY "W LETTERS" ELSE DISPLAY "W OTHER" END-IF
    STOP RUN.
