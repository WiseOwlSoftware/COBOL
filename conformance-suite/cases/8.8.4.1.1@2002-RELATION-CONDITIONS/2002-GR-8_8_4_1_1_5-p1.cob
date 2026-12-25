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
      *> REV puts B before A in the alphanumeric sequence and UCS-4
      *> puts A before B in the national one. Each mixed relation is
      *> of the national sequence, whichever operand is national: the
      *> last two fail if only a first operand is converted.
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
           IF NB > XA
               DISPLAY "NATIONAL FIRST B>A"
           ELSE
               DISPLAY "NATIONAL FIRST B<A"
           END-IF
           IF NB = XB
               DISPLAY "NATIONAL FIRST B=B"
           ELSE
               DISPLAY "NATIONAL FIRST B NOT = B"
           END-IF
           STOP RUN.
