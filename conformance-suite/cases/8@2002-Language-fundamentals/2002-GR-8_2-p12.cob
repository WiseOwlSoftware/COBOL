      *>--- conformance-case
      *> id: 2002-GR-8_2-p12
      *> rules: [2002-GR-8.2-p12]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.2 p12 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK: Rule
      *> governs "converting alphanumeric characters to national
      *> characters in locale-based evaluation of a relation condition";
      *> the test compares a national item only with itself; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           COLLATING SEQUENCE FOR NATIONAL IS LOC-N.
       SPECIAL-NAMES.
           ALPHABET LOC-N FOR NATIONAL IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       01 WS-N PIC N(3) USAGE NATIONAL VALUE N"ABC".
       PROCEDURE DIVISION.
           IF WS-A = WS-N
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF WS-N = WS-A
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
