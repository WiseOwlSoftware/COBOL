      *>--- conformance-case
      *> id: 2002-GR-7_2_12_3-5
      *> rules: [2002-GR-7.2.12.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.12.3 GR5 (FLAG-NATIVE-ARITHMETIC directive). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WEAK: GR5: 'If the FLAG-NATIVE-ARITHMETIC directive is not
      *> specified, the default is off.' GR4: 'If native arithmetic is
      *> in effect, no flagging ... occurs.'; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLAGNAT.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(4) VALUE 2.
       01 WS-B PIC 9(4) VALUE 3.
       01 WS-C PIC 9(4) VALUE 0.
       01 WS-E PIC Z(3)9.
       PROCEDURE DIVISION.
           ADD WS-A TO WS-B GIVING WS-C
           MOVE WS-C TO WS-E
           DISPLAY "SUM " WS-E
           DISPLAY "END"
           STOP RUN.
