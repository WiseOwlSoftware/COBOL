*>--- conformance-case
*> id: two_external_names_for_a_program_and_an_item
*> rules: [GR-8.3.2.2-p10, 2014-GR-8.3.1.1.1-p10, 2002-GR-8.3.1.1.1-p10]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of one-external-name-for-a-program-and-an-item: the program and the external item have two externalized names.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24KIND AS "SHAREDNAME".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AN-ITEM PIC X(4) EXTERNAL AS "OTHERNAME".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "ACCEPTED"
    STOP RUN.
