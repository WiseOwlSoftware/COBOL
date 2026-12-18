      *>--- conformance-case
      *> id: 2002-SR-13_16_47_2-6
      *> rules: [2002-SR-13.16.47.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.47.2 SR6 (SAME AS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEASFS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "SAMEOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC SAME AS WS-TEMPLATE.
       WORKING-STORAGE SECTION.
       01  WS-TEMPLATE.
           05 T-A PIC X(3).
           05 T-B PIC 9(2).
       01  WS-LEN PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE "ABC" TO T-A OF OUT-REC
           MOVE 42 TO T-B OF OUT-REC
           WRITE OUT-REC
           CLOSE OUT-FILE
           OPEN INPUT OUT-FILE
           READ OUT-FILE
           END-READ
           DISPLAY T-A OF OUT-REC
           DISPLAY T-B OF OUT-REC
           MOVE FUNCTION LENGTH(OUT-REC) TO WS-LEN
           DISPLAY WS-LEN
           CLOSE OUT-FILE
           STOP RUN.
