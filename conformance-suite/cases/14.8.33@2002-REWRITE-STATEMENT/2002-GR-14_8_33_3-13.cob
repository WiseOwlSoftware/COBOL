      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-13
      *> rules: [GR-14.9.35.4-1, 2002-GR-14.8.33.3-13,
      *>     2014-GR-14.9.33.3-13]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.35.4 GR1 is the same rule in 2023. Fails if REWRITE
      *> leaves the 99 that the program put in the FILE STATUS item.
      *> §2002:14.8.33.3 GR13 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RWTESTF"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX VALUE "99".
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "AAAAAAAAAA" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           READ F
           MOVE "99" TO WS-STAT
           MOVE "BBBBBBBBBB" TO F-REC
           REWRITE F-REC
           DISPLAY WS-STAT
           CLOSE F
           STOP RUN.
