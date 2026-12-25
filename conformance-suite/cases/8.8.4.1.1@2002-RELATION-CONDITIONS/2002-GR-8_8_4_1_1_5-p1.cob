      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_5-p1
      *> rules: [2002-GR-8.8.4.1.1.5-p1, 2014-GR-8.8.4.1.1.5-p1,
      *>    GR-8.8.4.2.6-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.5 p1 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 pilot by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ANNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE
               FOR ALPHANUMERIC IS REV
               FOR NATIONAL IS UCS.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A"
           ALPHABET UCS FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XA PIC X VALUE "A".
       01 XB PIC X VALUE "B".
       01 NB PIC N VALUE N"B".
       PROCEDURE DIVISION.
           IF XA < XB
               DISPLAY "AN A<B"
           ELSE
               DISPLAY "AN A>B"
           END-IF
           IF XA < NB
               DISPLAY "MIXED A<B"
           ELSE
               DISPLAY "MIXED A>B"
           END-IF
      *> The national operand first: the alphanumeric one is converted
      *> in the second place too, and N"B" is after N"A". By the
      *> alphanumeric sequence B is before A.
           IF NB > XA
               DISPLAY "MIXED B>A"
           ELSE
               DISPLAY "MIXED B<A"
           END-IF
           STOP RUN.
