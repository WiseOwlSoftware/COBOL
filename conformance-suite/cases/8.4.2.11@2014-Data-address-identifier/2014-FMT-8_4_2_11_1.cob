      *>--- conformance-case
      *> id: 2014-FMT-8_4_2_11_1
      *> rules: [2014-FMT-8.4.2.11.1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.11.1 (Data-address-identifier). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r37 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADNOOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 B BASED PIC X(5).
       01 X PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           SET P TO ADDRESS X
           SET ADDRESS OF B TO P
           DISPLAY B
           STOP RUN.
