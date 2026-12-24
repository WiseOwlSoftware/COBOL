      *>--- conformance-case
      *> id: 1985-GR-VII_2_3_1-p1
      *> rules: [1985-GR-VII.2.3.1-p1]
      *> accept: [85]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.3.1 p1 (THE FILE CONTROL ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R01BSEQALL.
      * 1985 VII.2.3: a sequential file control entry with every
      * clause of its general format but RECORD DELIMITER, clauses
      * after SELECT in a non-canonical order (SR1 "may appear in any
      * order"). RECORD DELIMITER names STANDARD-1, a tape element
      * (§1985:VII.2.8.3 SR2) an implementation without tapes need not
      * implement (§1985:I.1.5.2.5.1), or an implementor-name
      * (§1985:C.2 item 53).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL SQF
               FILE STATUS IS WS-FS
               ACCESS MODE IS SEQUENTIAL
               PADDING CHARACTER IS "*"
               ORGANIZATION IS SEQUENTIAL
               RESERVE 2 AREAS
               ASSIGN TO "r01bseqall.dat".
       DATA DIVISION.
       FILE SECTION.
       FD SQF RECORD CONTAINS 1 TO 5 CHARACTERS.
       01 SQ-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SQF.
           MOVE "HELLO" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQF.
           OPEN INPUT SQF.
           READ SQF AT END DISPLAY "EOF".
           DISPLAY "SEQ=" SQ-REC " FS=" WS-FS.
           CLOSE SQF.
           STOP RUN.
