      *>--- conformance-case
      *> id: 2002-RV-15_69_3-5
      *> rules: [2002-RV-15.69.3-5]
      *> accept: [2002]
      *> requires: [2002-B.3-8]
      *> source-format: fixed
      *>---
      *> §2002:15.69.3 RV5 (STANDARD-COMPARE function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: RV5: compared in accordance with the ordering
      *> table and ordering level being used, as specified in ISO/IEC
      *> 14651:2001; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 8: STANDARD-COMPARE is dependent
      *> upon an implementation of ISO/IEC 14651:2001; when support is
      *> not provided EC-ORDER-NOT-SUPPORTED is set (RV2) and the
      *> returned value is not defined, so '=' is not portable (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row 2002-DOC-B.3-8);
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The declarative: without ISO/IEC 14651 support the condition
      *> EC-ORDER-NOT-SUPPORTED is set (§2002:B.3 GR8) and is fatal;
      *> with checking off the implementor defines whether execution
      *> continues (§2002:14.5.12.1.2 GR5). Checking on, the declarative
      *> runs (GR2) and its STOP RUN prints the same line either way.
       >>TURN EC-ORDER-NOT-SUPPORTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC X(5) VALUE "HELLO".
       01  WS-B        PIC X(5) VALUE "HELLO".
       01  WS-R        PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ORD-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ORDER-NOT-SUPPORTED.
       ORD-ERR-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           MOVE FUNCTION STANDARD-COMPARE (WS-A WS-B) TO WS-R
           MOVE FUNCTION STANDARD-COMPARE (WS-A "HELLO") TO WS-R
           DISPLAY "ACCEPTED"
           STOP RUN.
