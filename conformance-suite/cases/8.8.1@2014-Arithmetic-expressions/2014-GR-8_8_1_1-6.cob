      *>--- conformance-case
      *> id: 2014-GR-8_8_1_1-6
      *> rules: [2014-GR-8.8.1.1-6, GR-8.8.1.2-6, 2002-GR-8.8.1.1-6,
      *>    2002-GR-14.5.12.1.5-T14.100, 2014-GR-14.6.12.1.5-T14.111,
      *>    GR-14.6.13.1.6-T13.136, GR-14.7.5-L3.1]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.1 GR6 (Arithmetic expressions). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-EXPONENTIATION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR6EC.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 0.
       01 M PIC S9 VALUE -1.
       01 G PIC S9 VALUE -8.
       01 H PIC 9V9 VALUE 0.5.
       01 R PIC S999 VALUE 7.
       01 E PIC -999.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = Z ** Z
               ON SIZE ERROR DISPLAY "A0 " FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "A0 NONE"
           END-COMPUTE
           SET LAST EXCEPTION TO OFF
           COMPUTE R = Z ** M
               ON SIZE ERROR DISPLAY "AN " FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "AN NONE"
           END-COMPUTE
           SET LAST EXCEPTION TO OFF
           COMPUTE R = G ** H
               ON SIZE ERROR DISPLAY "C  " FUNCTION EXCEPTION-STATUS
               NOT ON SIZE ERROR DISPLAY "C  NONE"
           END-COMPUTE
           MOVE R TO E DISPLAY "R=" E
           COMPUTE R = G ** 2
           MOVE R TO E DISPLAY "CI=" E
           STOP RUN.
