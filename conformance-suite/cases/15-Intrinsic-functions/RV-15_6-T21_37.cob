      *>--- conformance-case
      *> id: RV-15_6-T21_37
      *> rules: [RV-15.6-T21.37]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.6 (Intrinsic functions). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2023 new-10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HANATED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEN PIC ZZ9 USAGE NATIONAL.
       01 ED PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION HIGHEST-ALGEBRAIC(NEN) TO ED
           DISPLAY "HA=" ED
           STOP RUN.
