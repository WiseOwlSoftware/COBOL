      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_1-p1
      *> rules: [2002-GR-8.8.1.3.1-p1, 2014-GR-8.8.1.3.1-p1,
      *>    2014-GR-8.8.1.3.1.1-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1.3.1 p1 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 pilot by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PNEGZ.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M5   PIC S9 VALUE -5.
       01 Z    PIC S9 VALUE 0.
       01 R    PIC S9V9 SIGN LEADING SEPARATE.
       01 RE   PIC -9.9.
       01  R-E PIC +9.9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = M5 * 0
           MOVE R TO R-E
           DISPLAY "MULZ=" R-E
           COMPUTE R = Z / M5
           MOVE R TO R-E
           DISPLAY "DIVZ=" R-E
           COMPUTE R = - Z
           MOVE R TO R-E
           DISPLAY "NEGZ=" R-E
           COMPUTE R = M5 + 5
           MOVE R TO R-E
           DISPLAY "ADDZ=" R-E
           COMPUTE R = - Z * 3
           MOVE R TO RE
           DISPLAY "EDZ=" RE
           STOP RUN.
