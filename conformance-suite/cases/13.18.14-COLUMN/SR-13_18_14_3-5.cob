      *>--- conformance-case
      *> id: SR-13_18_14_3-5
      *> rules: [SR-13.18.14.3-5]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.3 SR5 (COLUMN clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLRULE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPFILE ASSIGN TO "COLRULE.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT INFILE ASSIGN TO "COLRULE.TXT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REPFILE REPORT IS RPT.
       FD  INFILE.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DETL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN NUMBER IS 1 PIC X(3) VALUE "ABC".
           05 COLUMN 6 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPFILE
           INITIATE RPT
           GENERATE DETL
           TERMINATE RPT
           CLOSE REPFILE
           OPEN INPUT INFILE
           PERFORM UNTIL WS-EOF = "Y"
               READ INFILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF IN-REC NOT = SPACES
                           DISPLAY FUNCTION TRIM(IN-REC TRAILING)
                       END-IF
               END-READ
           END-PERFORM
           CLOSE INFILE
           STOP RUN.
