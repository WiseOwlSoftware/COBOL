      *>--- conformance-case
      *> id: 2002-GR-14_8_45_3-3-2
      *> rules: [2002-GR-14.8.45.3-3, 2014-GR-14.9.45.3-3,
      *>    GR-14.9.49.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.45.3 GR3 (USE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> GR3 a) examines the USE statements that name a file before those
      *> of b), which name a mode. The one for INPUT is written first, so
      *> a compiler that takes the first that applies shows INPUT-DECL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USESEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "USESELF1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-INPUT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-INPUT-P.
           DISPLAY "INPUT-DECL".
       D-FILE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-FILE-P.
           DISPLAY "FILE-DECL".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           READ F1
           DISPLAY WS-STAT
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
