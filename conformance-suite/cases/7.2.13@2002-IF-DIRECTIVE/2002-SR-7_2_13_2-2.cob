      *>--- conformance-case
      *> id: 2002-SR-7_2_13_2-2
      *> rules: [2002-SR-7.2.13.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.13.2 SR2 (IF directive). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE VAR1 AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFDIR.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF VAR1 = 1
           DISPLAY "TEXT-1 INCLUDED"
       >>ELSE
           DISPLAY "TEXT-2 INCLUDED"
       >>END-IF
       >>IF VAR1 = 2
           DISPLAY "WRONG"
       >>ELSE
           DISPLAY "ELSE BRANCH"
       >>END-IF
           STOP RUN.
