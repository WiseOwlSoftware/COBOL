      *>--- conformance-case
      *> id: pb7862_capacity_register_report_sum
      *> rules: [GR-13.18.38.4-15, 2014-GR-13.18.38.3-15,
      *>     SR-13.18.54.3-5, 2014-SR-13.18.54.2-5]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7862. The addend of a SUM clause may be "a numeric
      *> data item not defined in the report section" (2014 13.18.54.2
      *> SR5, 2023 13.18.54.3 SR5), and the CAPACITY register is one
      *> (2014 13.18.38.3 GR15, 2023 13.18.38.4 GR15). Two GENERATEs
      *> with the capacity at 2 and 4 sum to 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7862S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "F.DAT"
           ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 2 TO 9.
       01 ED PIC Z9.
       01 ONE PIC 9 VALUE 1.
       REPORT SECTION.
       RD RPT CONTROL IS FINAL.
       01 DET TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 9 VALUE 7.
       01 CFG TYPE CONTROL FOOTING FINAL LINE PLUS 1.
          05 S1 COLUMN 1 PIC 99 SUM CAP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U SECTION.
           USE BEFORE REPORTING CFG.
       U-P.
           MOVE S1 TO ED.
           DISPLAY ED.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F.
           INITIATE RPT.
           GENERATE DET.
           SET CAP TO 4.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE F.
           DISPLAY "END".
           STOP RUN.
