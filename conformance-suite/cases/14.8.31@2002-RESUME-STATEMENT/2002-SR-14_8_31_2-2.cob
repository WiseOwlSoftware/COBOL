      *>--- conformance-case
      *> id: 2002-SR-14_8_31_2-2
      *> rules: [2002-SR-14.8.31.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.31.2 SR2 (RESUME statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RESUMET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9 VALUE 0.
       01 Q PIC 99 VALUE 0.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ZD-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       ZD-PARA.
           ADD 1 TO CNT
           DISPLAY "IN DECL"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       P1.
           MOVE 0 TO D
           DIVIDE 10 BY D GIVING Q
           DISPLAY "AFTER"
           DISPLAY CNT
           STOP RUN.
