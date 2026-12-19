      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_21-legal
      *> rules: [2002-RV-15.5-T22.21]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 21 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Table 22 row 21: EXCEPTION-LOCATION-N | | Nat
      *> | Implementor-defined location of statement causing an
      *> exception; a national function may be MOVEd to a PIC N item;
      *> what the text leaves to the implementor, which this test does
      *> not show: 'Implementor-defined location of statement causing an
      *> exception' (15.26: 'the implementor-defined location') leaves
      *> the returned string's content open, so only acceptance of the
      *> national function is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ELOCN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-LOC-N   PIC N(100).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION EXCEPTION-LOCATION-N TO WS-LOC-N
           DISPLAY "NATIONAL LOCATION OBTAINED"
           STOP RUN.
