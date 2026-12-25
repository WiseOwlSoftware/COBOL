      *>--- conformance-case
      *> id: control_with_two_operands
      *> rules: [SR-13.18.16.3-1, 2014-SR-13.18.16.2-1,
      *>    2002-SR-13.16.15.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.16.3 SR1 (§2014:13.18.16.2 SR1,
      *> §2002:13.16.15.2 SR1): "CONTROL and CONTROLS are
      *> synonyms." So CONTROL has two operands as CONTROLS may: CX
      *> is the major control and CY the minor one. A change of CY
      *> prints the footing of CY alone, a change of CX both, the
      *> minor one first; in a footing the controls have the values
      *> before the break. Fails if CONTROL takes one data-name
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109C01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M109C01.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X.
       01  CY PIC X.
       REPORT SECTION.
       RD  R1 CONTROL IS CX CY.
       01  D1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X SOURCE CY.
       01  CF-MIN TYPE CONTROL FOOTING CY LINE PLUS 1.
           03  COLUMN 1 PIC X SOURCE CY.
       01  CF-MAJ TYPE CONTROL FOOTING CX LINE PLUS 1.
           03  COLUMN 1 PIC X SOURCE CX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       MIN-S SECTION.
           USE BEFORE REPORTING CF-MIN.
       MIN-P.
           DISPLAY "MINOR " CX CY.
       MAJ-S SECTION.
           USE BEFORE REPORTING CF-MAJ.
       MAJ-P.
           DISPLAY "MAJOR " CX CY.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R1
           MOVE "A" TO CX
           MOVE "1" TO CY
           GENERATE D1
           DISPLAY "A1"
           MOVE "2" TO CY
           GENERATE D1
           DISPLAY "A2"
           MOVE "B" TO CX
           GENERATE D1
           DISPLAY "B2"
           TERMINATE R1
           CLOSE RPT
           STOP RUN.
