      *>--- conformance-case
      *> id: 2002-GR-12_2_5_3-2
      *> rules: [2002-GR-12.2.5.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.5.3 GR2 (OBJECT-COMPUTER paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: Computer-name-1 may provide a means for
      *> identifying equipment configuration, in which case
      *> computer-name-1 and its implied configuration are specified by
      *> each implementor; what the text leaves to the implementor,
      *> which this test does not show: GR2: 'computer-name-1 and its
      *> implied configuration are specified by each implementor' leaves
      *> which names exist and what they configure open, so TEST-MACHINE
      *> may be refused; only acceptance of a declared name is portable
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.1-100); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJCOMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(3) VALUE 5.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
           ADD 7 TO W
           MOVE W TO E
           DISPLAY "W=" E
           DISPLAY "OBJECT-COMPUTER OK"
           STOP RUN.
