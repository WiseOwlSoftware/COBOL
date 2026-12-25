*>--- conformance-case
*> id: external-linage-externality-at-2023
*> rules: [GR-14.8.4.2-p1]
*> flag: {kind: syntax, at: {from: 2023}, why: "the 2023 text states the rule among its general rules of conformance"}
*> control: external_linage_item_with_the_external_clause
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:14.8.4.2: "For each external file connector, the file status, linage and relative key data items shall be
*> external data items". WS-LN is the linage item of an external file and has no EXTERNAL clause. Fails if the
*> marked line is accepted in silence. The 1985 text has the rule too (§1985:VII.3.7.4 GR11c,
*> pb5982-external-linage-not-external).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XLNE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN "fdata".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL
           LINAGE IS WS-LN LINES *> <<
           .
       01 REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-LN PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "RUNS"
           STOP RUN.
