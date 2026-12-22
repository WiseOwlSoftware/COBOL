      *>--- conformance-case
      *> id: pb7862-capacity-register-control
      *> rules: [SR-13.18.38.3-32, 2014-SR-13.18.38.2-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7862. "Data-name-3 shall not be referenced as a
      *> receiving item, except as the operand of a variable-table
      *> format SET statement" (2014 13.18.38.2 SR32, 2023 13.18.38.3
      *> SR32). Before a control footing is printed "the corresponding
      *> prior controls are stored in the control data items" (2014
      *> 13.18.16.3 GR4 a, 2023 13.18.16.4 GR4 a), so a control data
      *> item receives. A lower prior capacity stored there would
      *> delete occurrences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7862C.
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
       RD RPT CONTROL IS CAP.
       01 DET TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 9 VALUE 7.
       01 CFG TYPE CONTROL FOOTING CAP LINE PLUS 1.
          05 S1 COLUMN 1 PIC 99 SUM ONE.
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
