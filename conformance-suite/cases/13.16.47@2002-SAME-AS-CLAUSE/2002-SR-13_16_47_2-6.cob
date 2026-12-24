      *>--- conformance-case
      *> id: 2002-SR-13_16_47_2-6
      *> rules: [SR-13.18.49.3-6, 2002-SR-13.16.47.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.47.2 SR6 (SAME AS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Valid OUT-REC SAME AS WS-TEMPLATE (no OBJECT REFERENCE) is fine
      *> for SR6, but DISPLAY T-B and DISPLAY WS-LEN show unedited
      *> numeric items, which the portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.49.3 SR6: WS-TEMPLATE has no object reference, so
      *> the file section may have it. Fails if the record is refused or
      *> is not written and read with its own items.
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
       01  WS-ED PIC -(3)9.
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
           MOVE T-B OF OUT-REC TO WS-ED
           DISPLAY WS-ED
           MOVE FUNCTION LENGTH(OUT-REC) TO WS-ED
           DISPLAY WS-ED
           CLOSE OUT-FILE
           STOP RUN.
