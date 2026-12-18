      *>--- conformance-case
      *> id: 2002-FMT-13_16_49_1
      *> rules: [2002-FMT-13.16.49.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.49.1 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELWHEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DATA-FILE ASSIGN TO "SELWHEN.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  DATA-FILE.
       01  REC-A SELECT WHEN IS-A.
           05  TYPE-A        PIC X.
               88  IS-A      VALUE "A".
           05  A-NUM         PIC 9(5).
       01  REC-B SELECT WHEN OTHER.
           05  TYPE-B        PIC X.
           05  B-TEXT        PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF            PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT DATA-FILE
           MOVE "A" TO TYPE-A
           MOVE 12345 TO A-NUM
           WRITE REC-A
           MOVE "B" TO TYPE-B
           MOVE "HELLO" TO B-TEXT
           WRITE REC-B
           CLOSE DATA-FILE
           OPEN INPUT DATA-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ DATA-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF IS-A
                           DISPLAY TYPE-A " " A-NUM
                       ELSE
                           DISPLAY TYPE-B " " B-TEXT
                       END-IF
               END-READ
           END-PERFORM
           CLOSE DATA-FILE
           STOP RUN.
