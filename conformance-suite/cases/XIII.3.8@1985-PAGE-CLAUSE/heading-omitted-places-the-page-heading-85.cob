      *>--- conformance-case
      *> id: heading-omitted-places-the-page-heading-85
      *> rules: [1985-GR-XIII.3.8.4-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.8.4 GR2 a.: "If the HEADING phrase is omitted,
      *> a value of one is assumed for integer-2." The page heading
      *> has LINE PLUS 2. No report heading stands before it, so its
      *> line is 2 plus integer-2 less one (§1985:XIII.3.10.7 GR3
      *> b.) = 2 + 1 - 1 = 2, and LINE-COUNTER is that line after it
      *> (GR4 a.). The USE procedure of the detail runs after the
      *> page heading (§1985:XIII.4.3.4 GR5) and before the detail
      *> is presented: it shows 2. The detail then stands on the
      *> line of FIRST DETAIL, 5 (§1985:XIII.3.10.8 GR4 b.). With
      *> integer-2 left at zero the page heading is on line 1; with
      *> integer-2 taken from FIRST DETAIL it is on line 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133HEAD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M133HEAD.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  LC-E  PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES FIRST DETAIL 5.
       01  TYPE PH LINE PLUS 2.
           02  COLUMN 1 PIC X(4) VALUE "HEAD".
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "DE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DE-SEC SECTION.
           USE BEFORE REPORTING DE-1.
       DE-PARA.
           MOVE LINE-COUNTER TO LC-E.
           DISPLAY "PAGE HEADING ON LINE " LC-E.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO LC-E.
           DISPLAY "DETAIL ON LINE " LC-E.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
