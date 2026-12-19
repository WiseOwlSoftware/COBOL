      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-L3_5
      *> rules: [2002-SR-8.3.1.1.1-L3.5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 SRL3.5 (COBOL words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> program-address-identifier is ADDRESS OF PROGRAM {identifier-1
      *> | literal-1 | program-prototype-name-1}; the program-name goes
      *> in a literal, so a bare SUBP names no item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
           SET PP TO ADDRESS OF PROGRAM "SUBP"
           IF PP = NULL
               DISPLAY "NULL"
           ELSE
               DISPLAY "SET"
           END-IF
           CALL PP
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION.
           DISPLAY "IN SUBP"
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
