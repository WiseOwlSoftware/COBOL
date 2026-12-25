*>--- conformance-case
*> id: pb989-function-definition-follows-the-specifier-control
*> rules: [GR-12.3.8.4-11, SR-12.3.8.3-10, SR-8.4.6.7-p1,
*>    2014-SR-12.3.7.2-10, 2002-SR-12.2.7.2-10]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb989-function-definition-follows-the-specifier: the definition of the function precedes the program
*> whose REPOSITORY paragraph names it, so the specifier is conforming, and the function gives 7 * 2 = 14.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB989LATEK.
DATA DIVISION.
LINKAGE SECTION.
01 L-X PIC 9(4).
01 L-R PIC 9(4).
PROCEDURE DIVISION USING L-X RETURNING L-R.
P.
    COMPUTE L-R = L-X * 2.
    GOBACK.
END FUNCTION PB989LATEK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB989N1K.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB989LATEK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-N PIC 9(4) VALUE 7.
01 WS-R PIC 9(4).
01 WS-E PIC Z9.
PROCEDURE DIVISION.
MAIN.
    COMPUTE WS-R = FUNCTION PB989LATEK(WS-N).
    MOVE WS-R TO WS-E.
    DISPLAY WS-E.
    STOP RUN.
END PROGRAM PB989N1K.
