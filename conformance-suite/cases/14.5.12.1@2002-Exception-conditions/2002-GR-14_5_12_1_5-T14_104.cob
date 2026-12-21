      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_104
      *> rules: [2002-GR-14.5.12.1.5-T14.104]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> ARITHMETIC IS STANDARD: by §2002:8.8.1.3.6 GR2d the
      *> exponentiations step 10**-40, 10**-160, 10**-640, then
      *> 10**-1280, below the standard intermediate's range, so
      *> EC-SIZE-UNDERFLOW is set (§2002:8.8.1.3.1 GR2) and, checking on,
      *> the declarative runs and STOP RUN ends the run unit.
      *> §2002:14.5.12.1.5 Table 14 row 104 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-UNDERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UFTEST.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC V9(5) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UF-SECTION SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-UNDERFLOW.
       UF-PARA.
           DISPLAY "UNDERFLOW"
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           COMPUTE R = 0.0000000001 ** 4 ** 4 ** 4 ** 4
           DISPLAY "NO UNDERFLOW"
           STOP RUN.
