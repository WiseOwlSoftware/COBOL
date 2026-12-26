      *>--- conformance-case
      *> id: report_varying_counter_beyond_99999
      *> rules: [GR-13.18.64.4-1, 2014-GR-13.18.64.3-1,
      *>    2002-GR-13.16.62.3-1, GR-13.18.64.4-2,
      *>    2014-GR-13.18.64.3-2, 2002-GR-13.16.62.3-2]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.4 GR1 (§2014:13.18.64.3 and §2002:13.16.62.3
      *> likewise): "Each entry containing a VARYING clause establishes
      *> an independent temporary integer data item that shall be large
      *> enough to contain the maximum expected value."
      *> K takes 99999, 100000 and 100001 for the three repetitions, at
      *> columns 1, 8 and 15. Fails if the item has a fixed small size:
      *> two or five digits, or one or two bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503RV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M503RV.DAT".
           SELECT INF ASSIGN TO "M503RV.DAT".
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
           05 COLUMN 1 PIC 9(6) OCCURS 3 STEP 7
                 VARYING K FROM 99999 BY 1 SOURCE K.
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
                       DISPLAY IN-REC(1:20)
                    END-IF
              END-READ
           END-PERFORM
           CLOSE INF
           STOP RUN.
