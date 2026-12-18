      *>--- conformance-case
      *> id: 2002-GR-7_2_5_2-2
      *> rules: [2002-GR-7.2.5.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.5.2 GR2 (Compile-time arithmetic expressions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTARITH.
       >>DEFINE CVX AS 7 / 2
       >>DEFINE CVY AS (0 - 7) / 2
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF CVX = 3
           DISPLAY "X IS 3"
       >>ELSE
           DISPLAY "X NOT 3"
       >>END-IF
       >>IF CVY = -3
           DISPLAY "Y IS -3"
       >>ELSE
           DISPLAY "Y NOT -3"
       >>END-IF
           STOP RUN.
