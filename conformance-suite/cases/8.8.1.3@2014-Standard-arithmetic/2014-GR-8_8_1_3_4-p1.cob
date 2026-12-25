      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_4-p1
      *> rules: [2014-GR-8.8.1.3.4-p1,
      *>    2002-GR-8.8.1.3.4-p1, 2014-GR-8.8.1.3.1-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.4 p1 (Standard arithmetic). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r29 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDMUL.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9V9(30) VALUE 1.114426942080939729806351396937.
       01 Y PIC 9V9(30) VALUE 1.212690184134198113286095743397.
       01 N PIC S9V9(30) VALUE -1.114426942080939729806351396937.
       01 R PIC -9.9(30).
       PROCEDURE DIVISION.
           COMPUTE R = X * X * X
           DISPLAY "CUBE   " R
           COMPUTE R = (Y * Y) * (Y * Y)
           DISPLAY "FOURTH " R
           COMPUTE R = X * X * N
           DISPLAY "NEG    " R
           STOP RUN.
