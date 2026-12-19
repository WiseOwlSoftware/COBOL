      *>--- conformance-case
      *> id: GR-8_5_2_3-2
      *> rules: [GR-8.5.2.3-2]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.2.3 GR2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWVAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWVALOUT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RWVALOUT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 VALUE "HELLO".
              10 COLUMN 7 VALUE "WORLD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IN-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF IN-REC NOT = SPACES
                           DISPLAY IN-REC(1:11)
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
