      *>--- conformance-case
      *> id: SR-12_4_6_3_3-10
      *> rules: [SR-12.4.6.3.3-10]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.6.3.3 SR10 (APPLY COMMIT clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCOMMIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "APCOMMIT.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       I-O-CONTROL.
           APPLY COMMIT ON OUT-FILE WS-CTR.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-CTR  PIC 9(3) VALUE 7.
       01  WS-CTR-E PIC ZZ9.
       PROCEDURE DIVISION.
           OPEN OUTPUT OUT-FILE
           DISPLAY "OPEN " WS-STAT
           MOVE "HELLO" TO OUT-REC
           WRITE OUT-REC
           DISPLAY "WRITE " WS-STAT
           ADD 1 TO WS-CTR
           CLOSE OUT-FILE
           DISPLAY "CLOSE " WS-STAT
           MOVE WS-CTR TO WS-CTR-E
           DISPLAY "CTR " WS-CTR-E
           STOP RUN.
