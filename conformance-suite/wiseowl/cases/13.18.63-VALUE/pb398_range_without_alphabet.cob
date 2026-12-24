      *>--- conformance-case
      *> id: pb398_range_without_alphabet
      *> rules: [DOC-A.1-203, GR-13.18.63.4-18, 2014-DOC-A.1-185]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.6.7 GR2: "When there is no IN alphabet-name phrase
      *> specified for the range, the collating sequence is defined
      *> by the implementor." WiseOwl COBOL's determination
      *> (docs/CONFORMANCE.md row DOC-A.1-203): the program collating
      *> sequence of the range's class. With the phrase:
      *> pb398_range_in_alphabet.
      *> AL puts Z first and A last, so "A" is greater than "M":
      *> the range A THRU M is empty and C is outside, M THRU A
      *> holds it. UCS puts N"A" before N"C": the range C THRU A is
      *> empty and N"B" is outside, A THRU C holds it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398NOPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE AL UCS.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA"
           ALPHABET UCS FOR NATIONAL IS UCS-4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-C PIC X VALUE "C".
           88  C-IN VALUE "M" THRU "A".
       01  WS-NB PIC N VALUE N"B".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-C
               WHEN "A" THRU "M" DISPLAY "A THRU M=IN"
               WHEN OTHER DISPLAY "A THRU M=OUT"
           END-EVALUATE
           IF C-IN
               DISPLAY "M THRU A=IN"
           ELSE
               DISPLAY "M THRU A=OUT"
           END-IF
           EVALUATE WS-NB
               WHEN N"C" THRU N"A" DISPLAY "NATIONAL C THRU A=IN"
               WHEN OTHER DISPLAY "NATIONAL C THRU A=OUT"
           END-EVALUATE
           EVALUATE WS-NB
               WHEN N"A" THRU N"C" DISPLAY "NATIONAL A THRU C=IN"
               WHEN OTHER DISPLAY "NATIONAL A THRU C=OUT"
           END-EVALUATE
           STOP RUN.
