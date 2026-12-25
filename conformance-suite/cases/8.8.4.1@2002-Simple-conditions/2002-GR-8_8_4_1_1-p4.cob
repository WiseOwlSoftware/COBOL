      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1-p4
      *> rules: [2002-GR-8.8.4.1.1-p4, 2014-GR-8.8.4.1.1-p4,
      *>    GR-8.8.4.2.1-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1 p4 (Simple conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 pilot by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPNB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GN GROUP-USAGE NATIONAL.
          05 GN-1 PIC N(2) VALUE N"AB".
       01 GB GROUP-USAGE BIT.
          05 GB-1 PIC 1(2) VALUE B"10".
       PROCEDURE DIVISION.
           IF GN = N"AB  "
               DISPLAY "NATGRP EQUAL"
           ELSE
               DISPLAY "NATGRP NOT EQUAL"
           END-IF
           IF GB = B"1000"
               DISPLAY "BITGRP EQUAL"
           ELSE
               DISPLAY "BITGRP NOT EQUAL"
           END-IF
           STOP RUN.
