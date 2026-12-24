      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_8-p2
      *> rules: [2002-GR-8.8.4.1.1.8-p2, 2014-GR-8.8.4.1.1.8-p2,
      *>    2014-FMT-12.3.6.1, 2014-GR-8.2-p12]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.8 p2 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 pilot by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:8.8.4.1.1.8 p2: the national program collating sequence
      *> is locale based, so locale-based comparison is used: under
      *> LC_COLLATE "apple" sorts before "Zebra"; an alphanumeric operand
      *> is converted to national and compared the same way.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS LOC-ALPHA.
       SPECIAL-NAMES.
           ALPHABET LOC-ALPHA FOR NATIONAL IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC N(5) VALUE N"apple".
       01 N2 PIC N(5) VALUE N"Zebra".
       01 A2 PIC X(5) VALUE "Zebra".
       PROCEDURE DIVISION.
           IF N1 < N2
               DISPLAY "LESS"
           ELSE
               DISPLAY "NOT LESS"
           END-IF
           IF N1 < A2
               DISPLAY "LESS AN"
           ELSE
               DISPLAY "NOT LESS AN"
           END-IF
           STOP RUN.
