      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_6-2
      *> rules: [2014-GR-8.8.1.3.6-2, 2014-GR-8.8.1.3.4-p1,
      *>    2002-GR-8.8.1.3.6-2, 2002-GR-8.8.1.3.4-p1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.6 GR2 (Standard arithmetic). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGPOW.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9V9(30) VALUE 1.114426942080939729806351396937.
       01 Y PIC 9V9(30) VALUE 1.212690184134198113286095743397.
       01 E3 PIC 9 VALUE 3.
       01 E4 PIC 9 VALUE 4.
       01 R PIC 9.9(30).
       PROCEDURE DIVISION.
      *> Each product is cut to 32 digits (8.8.1.3.4), the result is
      *> rounded to 31 when it is stored (8.8.1.3.1.3.1 rule 3).
      *> X * X = 1.2419474092358741951553481187929
      *> (X * X) * X = 1.3840596535000807237409356017654; the exact
      *> cube would be stored as ...1766.
      *> Y * Y = 1.4706174826954353254047457170129; its square is
      *> 2.1627157804094590187647858462283; the exact fourth power
      *> and ((Y * Y) * Y) * Y would be stored as ...6229.
           COMPUTE R = X ** 1
           DISPLAY "A " R
           COMPUTE R = X ** 2
           DISPLAY "B " R
           COMPUTE R = X ** 3
           DISPLAY "C " R
           COMPUTE R = X ** E3
           DISPLAY "C " R
           COMPUTE R = Y ** 4
           DISPLAY "D " R
           COMPUTE R = Y ** E4
           DISPLAY "D " R
           STOP RUN.
