      *>--- conformance-case
      *> id: GR-13_18_64_4-5
      *> rules: [GR-13.18.64.4-5, DOC-A.4.11-20,
      *>    2014-GR-14.6.12.1.5-T14.102, 2014-GR-13.18.64.3-5,
      *>    GR-14.6.13.1.6-T13.127]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.4 GR5 (VARYING clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.64.4 GR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-VARYING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYEXC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "VARYEXC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-START PIC 9V9 VALUE 1.5.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 OCCURS 3 STEP 3
              VARYING R-I FROM W-START BY 1
              PIC 99 SOURCE R-I.
       PROCEDURE DIVISION.
       DECLARATIVES.
       VARY-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-VARYING.
       VARY-ERR-PARA.
           DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DL
           DISPLAY "NO EXCEPTION"
           STOP RUN.
