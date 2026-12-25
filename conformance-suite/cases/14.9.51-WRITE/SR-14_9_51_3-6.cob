      *>--- conformance-case
      *> id: SR-14_9_51_3-6
      *> rules: [SR-14.9.51.3-6, 2014-FMT-14.9.47.1,
      *>    2014-SR-14.9.47.2-6, GR-14.9.51.4-5, 2014-GR-14.9.47.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.3 SR6 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRFROM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "WRFROM.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC        PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-NUM         PIC 9(3) VALUE 42.
       01  WS-TXT         PIC X(4) VALUE "WXYZ".
       01  WS-EOF         PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           WRITE OUT-REC FROM "ABC"
           WRITE OUT-REC FROM WS-NUM
           WRITE OUT-REC FROM WS-TXT
           CLOSE OUT-FILE
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY "[" OUT-REC "]"
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           STOP RUN.
