      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_5_2-4
      *> rules: [2002-SR-8.3.1.2.5.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.5.2 SR4 (Figurative constant values). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYMCHR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS STANDARD-1
           SYMBOLIC CHARACTERS SYM-A IS 66 IN STD-ALPHA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3).
       PROCEDURE DIVISION.
           MOVE SYM-A TO X
           DISPLAY X
           IF X = SYM-A
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
