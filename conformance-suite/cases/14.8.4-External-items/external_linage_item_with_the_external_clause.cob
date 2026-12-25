*>--- conformance-case
*> id: external_linage_item_with_the_external_clause
*> rules: [GR-14.8.4.2-p1]
*> accept: {from: 2023}
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:14.8.4.2: "For each external file connector, the file status, linage and relative key data items shall be
*> external data items". This is the program of external-linage-externality-at-2023 with the EXTERNAL clause of WS-LN:
*> it is compiled and runs. A compiler that refuses every LINAGE item of an external file refuses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XLNE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN "fdata".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL
           LINAGE IS WS-LN LINES
           .
       01 REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-LN PIC 99 EXTERNAL.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "RUNS"
           STOP RUN.
