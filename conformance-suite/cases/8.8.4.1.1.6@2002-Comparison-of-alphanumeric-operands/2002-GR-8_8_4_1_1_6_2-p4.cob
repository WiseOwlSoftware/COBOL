      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_6_2-p4
      *> rules: [2002-GR-8.8.4.1.1.6.2-p4]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.6.2 p4 (Comparison of alphanumeric operands).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: 8.8.4.1.1.6.2 applies only to locale-based
      *> comparison. The test names no LOCALE alphabet, so 8.8.4.1.1.6.1
      *> decides EQUAL and the p4 rule is never reached; what the text
      *> leaves to the implementor, which this test does not show: p4:
      *> 'If the locale does not define a collating sequence for all
      *> characters of the operands' - which locales exist and which
      *> characters their LC_COLLATE defines are the
      *> implementation's/environment's, not the standard's; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMPLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LOC-SEQ.
       SPECIAL-NAMES.
           ALPHABET LOC-SEQ FOR ALPHANUMERIC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1        PIC X(3) VALUE "ABC".
       01  A2        PIC X(5) VALUE "ABC  ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A1 = A2
               CONTINUE
           END-IF
           DISPLAY "COMPARED"
           STOP RUN.
