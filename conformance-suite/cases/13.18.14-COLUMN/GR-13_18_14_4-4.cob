      *>--- conformance-case
      *> id: GR-13_18_14_4-4
      *> rules: [GR-13.18.14.4-4, 2014-GR-13.18.14.3-4,
      *>    GR-14.6.13.1.6-T13.118, 2014-GR-14.6.12.1.5-T14.93]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.4 GR4 (COLUMN clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.18.14.4 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-COLUMN-OVERLAP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLOVL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "COLOVL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-A PIC X VALUE "Y".
       01  W-B PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "ABC" PRESENT WHEN W-A = "Y".
           05 COLUMN 3 PIC X(3) VALUE "XYZ" PRESENT WHEN W-B = "Y".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NO OVERLAP"
           ELSE
               DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           END-IF
           MOVE "Y" TO W-B
           GENERATE DET
           DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
