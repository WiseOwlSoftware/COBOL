      *>--- conformance-case
      *> id: GR-13_18_14_4-5
      *> rules: [GR-13.18.14.4-5, GR-14.6.13.1.6-T13.125]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: it reads the report file back, and that file's report writer logical record structure is the implementor's (§2023:13.4.5.4 GR4).
      *> §2023:13.18.14.4 GR5 (COLUMN clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.14.4 GR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWPW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWPWOUT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "RWPWOUT"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       FD  IN-FILE.
       01  IN-REC PIC X(30).
       WORKING-STORAGE SECTION.
       01  W-B PIC X VALUE "Y".
       01  W-C PIC X VALUE "N".
       01  WS-EOF PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 20 LINES 20 COLUMNS.
       01  DTL TYPE DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(10) VALUE "AAAAAAAAAA".
              10 COLUMN PLUS 2 PIC X(5) VALUE "BBBBB"
                 PRESENT WHEN W-B = "Y".
              10 COLUMN PLUS 2 PIC X(5) VALUE "CCCCC"
                 PRESENT WHEN W-C = "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DTL
           IF FUNCTION EXCEPTION-STATUS = SPACES
              DISPLAY "NO PAGE-WIDTH EXCEPTION"
           ELSE
              DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           END-IF
           MOVE "Y" TO W-C
           GENERATE DTL
           DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IN-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF IN-REC NOT = SPACES
                         DISPLAY "[" FUNCTION TRIM(IN-REC TRAILING)
                                 "]"
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
