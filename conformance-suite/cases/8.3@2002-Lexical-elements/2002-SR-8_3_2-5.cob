      *>--- conformance-case
      *> id: 2002-SR-8_3_2-5
      *> rules: [2002-SR-8.3.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.2 SR5 (Lexical elements). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITDLM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5) VALUE 'AB"CD'.
       01 B PIC X(5) VALUE "AB'CD".
       01 C PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY A
           DISPLAY B
           MOVE 'XYZ' TO C
           DISPLAY C
           IF X'4142' = X"4142"; DISPLAY "HEX-EQ" END-IF
           DISPLAY 'P', 'Q'
           DISPLAY FUNCTION UPPER-CASE('abc')
           DISPLAY "END".
           STOP RUN.
