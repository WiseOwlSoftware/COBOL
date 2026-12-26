      *>--- conformance-case
      *> id: 2002-GR-13_16_14_3-1
      *> rules: [GR-13.18.14.4-1, 2002-GR-13.16.14.3-1,
      *>    2014-SR-13.18.14.2-9, 2002-SR-13.16.14.2-9,
      *>    SR-13.18.14.3-9, 2002-GR-9.1.3-p2, 2014-GR-9.1.3-p2,
      *>    GR-9.1.3-p2]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.3 GR1 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.14.4 GR1. Fails if WORLD, whose entry has no COLUMN
      *> clause, is printed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLRULE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "COLRPT.DAT".
           SELECT IN-FILE ASSIGN TO "COLRPT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 20 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 20 CHARACTERS.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-X PIC X(5) VALUE "WORLD".
       01  WS-EOF PIC X VALUE "N".
       01  WS-FOUND PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
           05 SOURCE WS-X PIC X(5).
           05 COLUMN 7 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y" OR WS-FOUND = "Y"
               READ IN-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF IN-REC NOT = SPACES
                           MOVE "Y" TO WS-FOUND
                           DISPLAY "[" IN-REC(1:9) "]"
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
