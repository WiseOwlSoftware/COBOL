      *>--- conformance-case
      *> id: 2014-FMT-12_3_5_1
      *> rules: [2014-FMT-12.3.5.1]
      *> accept: [2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.5.1 (OBJECT-COMPUTER paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           X CLASSIFICATION FOR NATIONAL IS LOCALE
             ALPHANUMERIC SYSTEM-DEFAULT.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1
           ALPHABET NL FOR NATIONAL IS UCS-4
           LOCALE L1 IS "en-US".
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
