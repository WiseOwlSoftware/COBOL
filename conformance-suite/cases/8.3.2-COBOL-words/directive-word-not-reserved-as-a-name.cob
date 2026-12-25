*>--- conformance-case
*> id: directive-word-not-reserved-as-a-name
*> rules: [SR-8.3.2.1-2, 2014-SR-8.3.1.1-2, 2002-SR-8.3.1.1-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of directive-word-reserved-as-a-name: the item has the name DEFINE, a word of the table of §2023:8.12 that the
*> table of §2023:8.9 does not hold.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8DW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 DEFINE PIC X(3) VALUE "ABC".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DONE"
    STOP RUN.
