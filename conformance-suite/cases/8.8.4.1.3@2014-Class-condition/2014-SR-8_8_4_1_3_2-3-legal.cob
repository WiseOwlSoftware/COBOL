      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_3_2-3-legal
      *> rules: [2014-SR-8.8.4.1.3.2-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.3.2 SR3 (Class condition). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3-NATIONAL-OPERANDS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAL FOR NATIONAL IS UCS-4
           CLASS LET IS "a" THRU "z".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NA PIC N(3) VALUE N"abc".
       01  NB PIC N(3) VALUE N"010".
       PROCEDURE DIVISION.
       MAIN-P.
           IF NA IS ALPHABETIC
               DISPLAY "A T"
           ELSE
               DISPLAY "A F"
           END-IF
           IF NA IS ALPHABETIC-LOWER
               DISPLAY "L T"
           ELSE
               DISPLAY "L F"
           END-IF
           IF NA IS ALPHABETIC-UPPER
               DISPLAY "U T"
           ELSE
               DISPLAY "U F"
           END-IF
           IF NA IS LET
               DISPLAY "C T"
           ELSE
               DISPLAY "C F"
           END-IF
           IF NB IS LET
               DISPLAY "N T"
           ELSE
               DISPLAY "N F"
           END-IF
           IF NA IS NAL
               DISPLAY "S T"
           ELSE
               DISPLAY "S F"
           END-IF
           IF NB IS BOOLEAN
               DISPLAY "B T"
           ELSE
               DISPLAY "B F"
           END-IF
           IF NA IS BOOLEAN
               DISPLAY "O T"
           ELSE
               DISPLAY "O F"
           END-IF
           IF FUNCTION NATIONAL-OF("abc") IS ALPHABETIC-LOWER
               DISPLAY "F T"
           ELSE
               DISPLAY "F F"
           END-IF
           STOP RUN.
