      *>--- conformance-case
      *> id: 2002-GR-8_2-p12
      *> rules: [2002-GR-8.2-p12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p12 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 8.2 p12: the locale defines a national collating
      *> sequence with a correspondence for display characters, used in
      *> converting alphanumeric to national in locale-based comparison;
      *> what the text leaves to the implementor, which this test does
      *> not show: 8.2 p6: 'The implementor shall specify the manner in
      *> which the user default locale is defined'. The locale, its
      *> LC_COLLATE sequence and its alphanumeric-to-national
      *> correspondence are left open; LOCOBJ also names no
      *> SUITE-COMPUTER; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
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
       01 WS-N PIC N(3) USAGE NATIONAL VALUE N"ABC".
       PROCEDURE DIVISION.
           IF WS-N = WS-N
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
