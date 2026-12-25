*>--- conformance-case
*> id: function-argument-picture-differs
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2,
*>    2002-SR-14.7.1.2.1-L2.2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the descriptions of
*>    the argument and the formal parameter are in the text"}
*> control: function-argument-picture-differs-control
*> source-format: free
*>---
*> §2014:14.8.1.2.1 item 2: if the activated element is "a function",
*> "the definition of the formal parameter and the definition of the
*> argument shall have the same BLANK WHEN ZERO, DYNAMIC LENGTH,
*> JUSTIFIED, PICTURE, SIGN, and USAGE clauses". N is an identifier
*> permitted as a receiving operand, so it is passed by reference.
*> N, PIC 9(3)V9, and P, PIC 9(4), are both of class and category
*> numeric and of four digits: only the PICTURE clauses differ.
*> Fails if a compiler compares the clauses for a program and a method
*> and not for a function.
IDENTIFICATION DIVISION.
FUNCTION-ID. FARGPIC.
DATA DIVISION.
LINKAGE SECTION.
01 P PIC 9(4).
01 R PIC 9(4).
PROCEDURE DIVISION USING P RETURNING R.
MAIN-P.
    ADD 1 P GIVING R
    GOBACK.
END FUNCTION FARGPIC.
IDENTIFICATION DIVISION.
PROGRAM-ID. FARGPICM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION FARGPIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9(3)V9 VALUE 41.
01 E PIC Z(3)9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION FARGPIC(N) TO E *> <<
    DISPLAY "R=" E
    STOP RUN.
END PROGRAM FARGPICM.
