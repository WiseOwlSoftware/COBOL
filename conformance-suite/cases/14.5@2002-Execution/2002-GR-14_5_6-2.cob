      *>--- conformance-case
      *> id: 2002-GR-14_5_6-2
      *> rules: [2002-GR-14.5.6-2]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.5.6 GR2 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 14.5.6
      *> GR2: if CHARACTER CLASSIFICATION is specified, category
      *> LC_CTYPE in the specified locale is used for class test and
      *> UPPER-CASE/LOWER-CASE; what the text leaves to the implementor,
      *> which this test does not show: SYSTEM-DEFAULT names the
      *> implementor's system default locale. Its LC_CTYPE content is
      *> the locale's, not COBOL's, so what the class test and case
      *> functions yield under it is open. The test also names
      *> computer-name X; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCLASS2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS SYSTEM-DEFAULT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DONE  PIC X(15) VALUE "CLAUSE ACCEPTED".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-DONE
           STOP RUN.
