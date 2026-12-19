      *>--- conformance-case
      *> id: 2002-GR-8_8_1_2-p1
      *> rules: [2002-GR-8.8.1.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1.2 p1 (Arithmetic expressions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: Native arithmetic is an implementor-defined method
      *> of evaluating an arithmetic expression, an arithmetic
      *> statement; it is in effect when ARITHMETIC IS NATIVE is
      *> specified; what the text leaves to the implementor, which this
      *> test does not show: "Native arithmetic is an
      *> implementor-defined method ... The implementor shall specify
      *> techniques used for native arithmetic." Intermediate precision
      *> and technique are open. Only the clause's acceptance and exact
      *> small-integer results are portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATARITH.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 7.
       01 B PIC 99 VALUE 5.
       01 R PIC 999 VALUE 0.
       01 E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE R = A + B * 2
           MOVE R TO E
           DISPLAY E
           ADD A TO B
           MOVE B TO E
           DISPLAY E
           DISPLAY "NATIVE OK"
           STOP RUN.
