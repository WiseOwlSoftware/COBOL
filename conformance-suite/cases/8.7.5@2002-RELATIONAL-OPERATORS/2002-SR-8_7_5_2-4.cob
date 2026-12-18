      *>--- conformance-case
      *> id: 2002-SR-8_7_5_2-4
      *> rules: [2002-SR-8.7.5.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.5.2 SR4 (Relational operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELGT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-VAL PIC 9 VALUE 5.
       01 B-VAL PIC 9 VALUE 5.
       01 C-VAL PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A-VAL > B-VAL
               DISPLAY "SYM EQUAL: TRUE"
           ELSE
               DISPLAY "SYM EQUAL: FALSE"
           END-IF
           IF A-VAL GREATER THAN B-VAL
               DISPLAY "WORD EQUAL: TRUE"
           ELSE
               DISPLAY "WORD EQUAL: FALSE"
           END-IF
           IF A-VAL > C-VAL
               DISPLAY "SYM GREATER: TRUE"
           ELSE
               DISPLAY "SYM GREATER: FALSE"
           END-IF
           IF A-VAL GREATER THAN C-VAL
               DISPLAY "WORD GREATER: TRUE"
           ELSE
               DISPLAY "WORD GREATER: FALSE"
           END-IF
           IF C-VAL > A-VAL
               DISPLAY "SYM LESS: TRUE"
           ELSE
               DISPLAY "SYM LESS: FALSE"
           END-IF
           IF C-VAL GREATER THAN A-VAL
               DISPLAY "WORD LESS: TRUE"
           ELSE
               DISPLAY "WORD LESS: FALSE"
           END-IF
           STOP RUN.
