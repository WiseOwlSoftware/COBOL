      *>--- conformance-case
      *> id: GR-7_3_11_4-2
      *> rules: [GR-7.3.11.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.11.4 GR2 (DEFINE directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFOFF.
       PROCEDURE DIVISION.
       >>DEFINE MYVAR AS 1
       >>IF MYVAR IS DEFINED
           DISPLAY "STEP1 DEFINED"
       >>ELSE
           DISPLAY "STEP1 NOT DEFINED"
       >>END-IF
       >>DEFINE MYVAR AS OFF
       >>IF MYVAR IS DEFINED
           DISPLAY "STEP2 DEFINED"
       >>ELSE
           DISPLAY "STEP2 NOT DEFINED"
       >>END-IF
       >>IF MYVAR IS NOT DEFINED
           DISPLAY "STEP3 OFF"
       >>END-IF
       >>DEFINE MYVAR AS 2
       >>IF MYVAR IS DEFINED
           DISPLAY "STEP4 DEFINED"
       >>END-IF
       >>IF MYVAR = 2
           DISPLAY "STEP5 TWO"
       >>ELSE
           DISPLAY "STEP5 OTHER"
       >>END-IF
           STOP RUN.
