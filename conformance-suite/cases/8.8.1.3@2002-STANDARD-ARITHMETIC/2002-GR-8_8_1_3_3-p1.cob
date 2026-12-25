      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_3-p1
      *> rules: [2002-GR-8.8.1.3.3-p1, 2014-GR-8.8.1.3.3-p1, 2002-GR-8.8.1.3.2-p1, 2014-GR-8.8.1.3.2-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:8.8.1.3.3 p1 (Standard arithmetic). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 pilot by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDSUB.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 100.
       01 B PIC V9(31)
           VALUE .0000000000000000000000000000005.
       01 R PIC V9(31) VALUE ZERO.
       01 E PIC .9(31).
       PROCEDURE DIVISION.
           COMPUTE R = (A - B) - 99
           MOVE R TO E
           DISPLAY E
           COMPUTE R = (A + (- B)) - 99
           MOVE R TO E
           DISPLAY E
           STOP RUN.
