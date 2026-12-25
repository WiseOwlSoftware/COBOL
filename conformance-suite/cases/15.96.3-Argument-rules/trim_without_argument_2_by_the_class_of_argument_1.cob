*>--- conformance-case
*> id: trim_without_argument_2_by_the_class_of_argument_1
*> rules: [AR-15.96.3-3, AR-15.96.3-1, RV-15.6-T21.90]
*> accept: {from: 2023}
*> source-format: free
*>---
*> TRIM without argument-2 removes alphanumeric spaces from an alphabetic
*> or alphanumeric argument-1 and national spaces from a national one
*> (§2023:15.96.3 AR3). The length shows what is left: a national item
*> compared with alphanumeric spaces would keep its eight characters.
IDENTIFICATION DIVISION.
PROGRAM-ID. TRIMDEF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X8 PIC X(8) VALUE "  A B   ".
01 A8 PIC A(8) VALUE "   A B  ".
01 N8 PIC N(8) VALUE N" A B    ".
01 L PIC 9.
01 X REDEFINES L PIC X.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE L = FUNCTION LENGTH(FUNCTION TRIM(X8))
    DISPLAY "ALPHANUMERIC " X " [" FUNCTION TRIM(X8) "]"
    COMPUTE L = FUNCTION LENGTH(FUNCTION TRIM(A8))
    DISPLAY "ALPHABETIC   " X " [" FUNCTION TRIM(A8) "]"
    COMPUTE L = FUNCTION LENGTH(FUNCTION TRIM(N8))
    DISPLAY "NATIONAL     " X
    IF FUNCTION TRIM(N8) = N"A B" DISPLAY "A B"
    ELSE DISPLAY "ANOTHER VALUE" END-IF
    STOP RUN.
