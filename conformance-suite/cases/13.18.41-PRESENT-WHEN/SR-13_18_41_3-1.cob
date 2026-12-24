      *>--- conformance-case
      *> id: SR-13_18_41_3-1
      *> rules: [SR-13.18.41.3-1]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it reads the report file back, and that file's report writer logical record structure is the implementor's (§2023:13.4.5.4 GR4).
      *> §2023:13.18.41.3 SR1 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.51.4 GR25) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRESWHEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPFILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT INFILE ASSIGN TO "RPTOUT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REPFILE
           REPORT IS RPT.
       FD  INFILE.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC 9 VALUE 0.
       01  WS-EOF  PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "ONE"
              PRESENT WHEN WS-FLAG = 1.
           05 COLUMN 1 PIC X(3) VALUE "TWO"
              PRESENT WHEN WS-FLAG = 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPFILE
           INITIATE RPT
           MOVE 1 TO WS-FLAG
           GENERATE DL
           MOVE 2 TO WS-FLAG
           GENERATE DL
           TERMINATE RPT
           CLOSE REPFILE
           OPEN INPUT INFILE
           PERFORM UNTIL WS-EOF = "Y"
              READ INFILE
                 AT END
                    MOVE "Y" TO WS-EOF
                 NOT AT END
                    IF IN-REC NOT = SPACES
                       DISPLAY FUNCTION TRIM(IN-REC)
                    END-IF
              END-READ
           END-PERFORM
           CLOSE INFILE
           STOP RUN.
