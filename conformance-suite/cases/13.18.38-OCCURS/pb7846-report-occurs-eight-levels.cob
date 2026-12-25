      *>--- conformance-case
      *> id: pb7846-report-occurs-eight-levels
      *> rules: [SR-13.18.38.3-10, 2014-SR-13.18.38.2-10, 2002-SR-13.16.36.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7846_report_seven_levels_are_legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2002 13.16.36.2 SR9 (2014 13.18.38.2 SR10, 2023 13.18.38.3 SR10), headed "FORMATS 1 AND 3" (format 3 is
      *> report-writer): "If the DEPENDING ON phrase is not specified, an OCCURS clause may be subordinate to a data description
      *> entry that contains another OCCURS clause as long as the number of subscripts required does not exceed seven."
      *> The eighth OCCURS clause of the report group's nested entries, at level 09, makes eight levels of repetition.
      *> WiseOwl refuses it with COBOL2646; the conforming control is pb7846_report_seven_levels_are_legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7846A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7846A.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9 VALUE 7.
       01  WS-R PIC 9.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE LINE PLUS 1.
           02  OCCURS 1 TIMES.
           03  OCCURS 1 TIMES.
           04  OCCURS 1 TIMES.
           05  OCCURS 1 TIMES.
           06  OCCURS 1 TIMES.
           07  OCCURS 1 TIMES.
           08  OCCURS 1 TIMES.
<<         09  OCCURS 1 TIMES.
           10  COLUMN PLUS 1 PIC X VALUE "X".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           DISPLAY "OK".
           STOP RUN.
