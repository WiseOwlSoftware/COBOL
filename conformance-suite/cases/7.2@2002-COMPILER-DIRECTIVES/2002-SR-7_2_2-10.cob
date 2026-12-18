      *>--- conformance-case
      *> id: 2002-SR-7_2_2-10
      *> rules: [2002-SR-7.2.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.2 SR10 (Compiler directives). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE NUMVAR AS 5
       >>DEFINE TXTVAR AS "ABC"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIRLIT.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF NUMVAR = 5
           DISPLAY "FIVE"
       >>ELSE
           DISPLAY "OTHER"
       >>END-IF
       >>IF TXTVAR = "ABC"
           DISPLAY "ABC"
       >>ELSE
           DISPLAY "NOT ABC"
       >>END-IF
           STOP RUN.
