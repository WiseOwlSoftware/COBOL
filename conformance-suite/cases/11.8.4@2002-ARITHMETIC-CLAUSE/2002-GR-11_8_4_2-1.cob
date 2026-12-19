      *>--- conformance-case
      *> id: 2002-GR-11_8_4_2-1
      *> rules: [2002-GR-11.8.4.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.4.2 GR1 (ARITHMETIC clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: if NATIVE is specified, arithmetic
      *> expressions use techniques "specified by the implementor";
      *> arithmetic statements use native arithmetic of 8.8.1.2; what
      *> the text leaves to the implementor, which this test does not
      *> show: "the techniques used in handling arithmetic expressions
      *> and intrinsic functions shall be those specified by the
      *> implementor". This leaves the precision of intermediates and
      *> how results are produced open. Also DISPLAY of unedited numeric
      *> C is implementor-formatted; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARITHN.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(24) VALUE "ARITHMETIC NATIVE OK".
       PROCEDURE DIVISION.
           DISPLAY MSG
           STOP RUN.
