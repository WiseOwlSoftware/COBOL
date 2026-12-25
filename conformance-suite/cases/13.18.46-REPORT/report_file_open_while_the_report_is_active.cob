      *>--- conformance-case
      *> id: report_file_open_while_the_report_is_active
      *> rules: [GR-13.18.46.4-2, 2014-GR-13.18.46.3-2,
      *>    2002-GR-13.16.44.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:13.18.46.4 GR2: "After execution of an INITIATE statement
      *> and before the execution of a TERMINATE statement for the same
      *> report, no OPEN or CLOSE statements shall be executed that
      *> reference the report file." (§2014:13.18.46.3 GR2 and
      *> §2002:13.16.44.3 GR2 say the same.)
      *> The report file is open from before the INITIATE, so an OPEN
      *> then is one of a file in the open mode: I-O status 41
      *> (§2023:9.1.13.7), and the USE procedure runs. The report is
      *> still active and ends in the normal way.
      *> Fails if the OPEN is completed. The CLOSE is in
      *> pb893_close_report_completes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPACTOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "repactop.rpt"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       REPORT SECTION.
       RD  R-1.
       01  DET-A TYPE DE LINE PLUS 1.
           02 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RPT.
       D-P.
           DISPLAY "OPEN OF AN ACTIVE REPORT " ST
           RESUME AT P2.
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT RPT
           DISPLAY "OPEN " ST
           INITIATE R-1
           GENERATE DET-A
           OPEN OUTPUT RPT
           DISPLAY "WRONG: OPEN COMPLETED".
       P2.
           TERMINATE R-1
           CLOSE RPT
           DISPLAY "CLOSE " ST
           STOP RUN.
