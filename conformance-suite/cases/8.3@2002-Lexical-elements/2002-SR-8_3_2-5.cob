      *>--- conformance-case
      *> id: 2002-SR-8_3_2-5
      *> rules: [2002-SR-8.3.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.2 SR5 (Lexical elements). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> 8.8.4.1.1: "A relation condition shall contain at least one
      *> reference to an operand that is not a literal"; line 13
      *> compares X'4142' with X"4142"; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITDLM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5) VALUE 'AB"CD'.
       01 B PIC X(5) VALUE "AB'CD".
       01 C PIC X(3).
       01 H PIC X(2) VALUE X'4142'.
       PROCEDURE DIVISION.
           DISPLAY A
           DISPLAY B
           MOVE 'XYZ' TO C
           DISPLAY C
           IF H = X"4142"; DISPLAY "HEX-EQ" END-IF
           DISPLAY 'P', 'Q'
           DISPLAY FUNCTION UPPER-CASE('abc')
           DISPLAY "END".
           STOP RUN.
