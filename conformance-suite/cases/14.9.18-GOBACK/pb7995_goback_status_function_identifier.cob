*>--- conformance-case
*> id: pb7995_goback_status_function_identifier
*> rules: [SR-14.9.18.3-6]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The status operand of GOBACK is identifier-2, and it "shall reference an integer data item or a data item with usage display
*> or usage national" (§2023:14.9.18.3 SR6). A function-identifier is an identifier (§2023:8.4.3.1.2 Format 1).
*> WHY IT CAN FAIL: a status phrase that takes only a data-name refuses the source; one that drops the operand ends the run unit
*> with the error indication of the ERROR phrase, and the value "00" passed to the operating system is success.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB7995GF.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(2).
PROCEDURE DIVISION RETURNING R.
MAIN-F.
    DISPLAY "STATUS FUNCTION" MOVE "00" TO R
    GOBACK.
END FUNCTION PB7995GF.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB7995G.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB7995GF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    IF N = 2 GOBACK WITH ERROR STATUS FUNCTION INTEGER(7.5) END-IF
    GOBACK WITH ERROR STATUS FUNCTION PB7995GF.
END PROGRAM PB7995G.
