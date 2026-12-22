      *>--- conformance-case
      *> id: 2014-GR-13_18_57_3-7-2
      *> rules: [2014-GR-13.18.57.3-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.57.3 GR7 (TYPE clause). A refusal: the rule forbids
      *> line 18 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2199 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2014GR13185737BLOWER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "D2014GR13185737BLOWER.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  YR PIC 9 VALUE 1.
       01  MO PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R CONTROLS ARE YR MO PAGE LIMIT 12 LINES HEADING 1
           FIRST DETAIL 2.
       01  HY TYPE CH YR OR PAGE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "HY".
       01  HM TYPE CH MO LINE 2.
           03  COLUMN 1 PIC X(2) VALUE "HM".
       01  DE1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DE1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DE1.
           TERMINATE R.
           CLOSE PRT.
           STOP RUN.
