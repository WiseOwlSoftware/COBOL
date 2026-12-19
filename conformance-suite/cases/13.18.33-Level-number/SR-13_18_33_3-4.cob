      *>--- conformance-case
      *> id: SR-13_18_33_3-4
      *> rules: [SR-13.18.33.3-4]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.33.3 SR4 (Level-number). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDLEVEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RDLVOUT.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RDLVOUT.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC              PIC X(80).
       WORKING-STORAGE SECTION.
       01  WS-A                PIC X(5).
       01  WS-EOF              PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL.
           05  LINE PLUS 1.
               49  COLUMN 1 PIC X(5) SOURCE WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "ALPHA" TO WS-A
           GENERATE DL
           MOVE "OMEGA" TO WS-A
           GENERATE DL
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y"
               MOVE SPACES TO IN-REC
               READ IN-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF IN-REC(1:5) NOT = SPACES
                           DISPLAY IN-REC(1:5)
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
