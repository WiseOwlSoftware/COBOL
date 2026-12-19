      *>--- conformance-case
      *> id: 2002-RV-15_13-p2
      *> rules: [2002-RV-15.13-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.13 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 15.13 p2: 'The type of this function is alphanumeric.' Ref-mod
      *> and comparison to "B" show it, but CHAR/ORD read a native
      *> collating sequence the program never fixes; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALNUMF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD-SEQ.
       SPECIAL-NAMES.
           ALPHABET STD-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION CHAR(67)(1:1) TO WS-C
           DISPLAY WS-C
           IF FUNCTION CHAR(67) = "B"
               DISPLAY "ALNUM COMPARE OK"
           ELSE
               DISPLAY "ALNUM COMPARE BAD"
           END-IF
           STOP RUN.
