*>--- conformance-case
*> id: pb7369-use-global-exception-condition
*> rules: [FMT-14.9.49.2, 2014-FMT-14.9.45.1]
*> source-format: free
*> portable: unverified
*>---
*> ISO 14.9.49.2 prints [GLOBAL] in Format 1 (file-exception) and Format 2 (reporting) only;
*> Format 3, USE AFTER {EXCEPTION CONDITION | EC}, has no GLOBAL. The fault is the word GLOBAL,
*> and the refusal names it (COBOL2269), not CONDITION read as a file-name of Format 1.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7369U.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 QUANTITY PIC 9 VALUE 9.
PROCEDURE DIVISION.
DECLARATIVES.
SIZE-HANDLER SECTION.
    USE GLOBAL AFTER EXCEPTION CONDITION EC-SIZE-OVERFLOW.
SIZE-PARAGRAPH.
    DISPLAY "SIZE ERROR HANDLED".
END DECLARATIVES.
MAIN-SECTION SECTION.
MAIN-PARAGRAPH.
    ADD 1 TO QUANTITY
    STOP RUN.
