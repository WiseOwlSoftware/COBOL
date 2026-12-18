      *>--- conformance-case
      *> id: 2002-SR-13_16_49_2-4
      *> rules: [2002-SR-13.16.49.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.49.2 SR4 (SELECT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELWHEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW-FILE ASSIGN TO "SELWHEN.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SW-FILE.
       01  REC-A SELECT WHEN IS-A.
           05  A-TYPE        PIC X.
               88  IS-A      VALUE "A".
           05  A-DATA        PIC X(5).
           05  FILLER        PIC X(4).
       01  REC-B SELECT WHEN IS-B.
           05  B-TYPE        PIC X.
               88  IS-B      VALUE "B".
           05  B-NUM         PIC 9(4).
           05  FILLER        PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF            PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SW-FILE
           MOVE SPACES TO REC-A
           MOVE "A" TO A-TYPE
           MOVE "HELLO" TO A-DATA
           WRITE REC-A
           MOVE SPACES TO REC-B
           MOVE "B" TO B-TYPE
           MOVE 1234 TO B-NUM
           WRITE REC-B
           CLOSE SW-FILE
           OPEN INPUT SW-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ SW-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF IS-A
                           DISPLAY "A " A-DATA
                       END-IF
                       IF IS-B
                           DISPLAY "B " B-NUM
                       END-IF
               END-READ
           END-PERFORM
           CLOSE SW-FILE
           STOP RUN.
