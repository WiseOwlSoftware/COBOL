*>--- conformance-case
*> id: conversion_skips_the_not_phrase
*> rules: [GR-14.6.13.1.4-3, 2014-GR-14.6.12.1.3-2, 2002-GR-14.5.12.1.3-2, DOC-A.1-31]
*> accept: {from: 2002}
*> requires: [A.3-16]
*> source-format: free
*> portable: unverified
*>---
*> A condition the run time raises while the statement runs, from COBOL-2002 on. "€" has no one-byte image, so B, a binary
*> view of it, is 63 and the nonfatal EC-DATA-CONVERSION exists (WiseOwl COBOL's determination DOC-A.1-31). After the
*> declarative, "If a conditional phrase with a NOT phrase is specified in the interrupted statement," that
*> imperative-statement "is not executed" (§2023:14.6.13.1.4 3), §2014:14.6.12.1.3 2), §2002:14.5.12.1.3 2)). Each statement
*> is executed first with "A" in the item, where nothing interrupts it and the NOT phrase runs.
>>TURN EC-DATA-CONVERSION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. CNVNOT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 GA PIC X.
01 V REDEFINES G.
   05 B BINARY-CHAR UNSIGNED.
01 TT.
   05 T PIC X OCCURS 99 VALUE "T".
01 A PIC 9(4).
01 S PIC X(4).
PROCEDURE DIVISION.
DECLARATIVES.
D-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-CONVERSION.
D-P.
    DISPLAY "D".
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    MOVE 7 TO A
    MOVE "A" TO GA PERFORM ADD-P
    MOVE "€" TO GA PERFORM ADD-P
    MOVE "A" TO GA PERFORM COMPUTE-P
    MOVE "€" TO GA PERFORM COMPUTE-P
    MOVE "A" TO GA PERFORM STRING-P
    MOVE "€" TO GA PERFORM STRING-P
    MOVE "A" TO GA PERFORM UNSTRING-P
    MOVE "€" TO GA PERFORM UNSTRING-P
    STOP RUN.
ADD-P.
    ADD B TO A NOT ON SIZE ERROR DISPLAY "ADD NOT PHRASE" END-ADD
    DISPLAY "ADD END".
COMPUTE-P.
    COMPUTE A = B + 1 NOT ON SIZE ERROR DISPLAY "COMPUTE NOT PHRASE" END-COMPUTE
    DISPLAY "COMPUTE END".
STRING-P.
    STRING T(B) DELIMITED BY SIZE INTO S NOT ON OVERFLOW DISPLAY "STRING NOT PHRASE" END-STRING
    DISPLAY "STRING END".
UNSTRING-P.
    UNSTRING T(B) INTO S NOT ON OVERFLOW DISPLAY "UNSTRING NOT PHRASE" END-UNSTRING
    DISPLAY "UNSTRING END".
END PROGRAM CNVNOT.
