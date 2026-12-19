      *>--- conformance-case
      *> id: 2002-SR-7_2_2-4
      *> rules: [2002-SR-7.2.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.2 SR4 (Compiler directives). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: When
      *> the reference format is free-form, a compiler directive may be
      *> followed only by space characters and an optional inline
      *> comment; by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DIRFREE.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     >>SOURCE FORMAT IS FREE
>>SOURCE FORMAT IS FREE      *> spaces and comment
    DISPLAY "FREE OK"
>>SOURCE FORMAT IS FIXED   *> back to fixed form
000600     DISPLAY "FIXED OK"
000700     STOP RUN.
