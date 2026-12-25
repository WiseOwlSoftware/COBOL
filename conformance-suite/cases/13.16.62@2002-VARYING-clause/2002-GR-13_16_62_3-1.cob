      *>--- conformance-case
      *> id: 2002-GR-13_16_62_3-1
      *> rules: [2002-GR-13.16.62.3-1, 2014-GR-13.18.64.3-1,
      *>    2014-GR-13.18.64.3-3, GR-13.18.64.4-1,
      *>    2002-GR-13.16.62.3-3, GR-13.18.64.4-3, GR-13.18.64.4-2,
      *>    2014-GR-13.18.64.3-2, 2002-GR-13.16.62.3-2]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.62.3 GR1 (VARYING clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "VARYT.DAT".
           SELECT INF ASSIGN TO "VARYT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT
           RECORD CONTAINS 40 CHARACTERS
           REPORT IS R.
       FD  INF
           RECORD CONTAINS 40 CHARACTERS.
       01  IN-REC PIC X(40).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       REPORT SECTION.
       RD  R.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC 99 OCCURS 12 STEP 3
                 VARYING K SOURCE K.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT
           INITIATE R
           GENERATE DL
           TERMINATE R
           CLOSE RPT
           OPEN INPUT INF
           PERFORM UNTIL EOF-FLAG = "Y"
              READ INF
                 AT END
                    MOVE "Y" TO EOF-FLAG
                 NOT AT END
                    IF IN-REC NOT = SPACES
                       DISPLAY IN-REC(1:35)
                    END-IF
              END-READ
           END-PERFORM
           CLOSE INF
           STOP RUN.
