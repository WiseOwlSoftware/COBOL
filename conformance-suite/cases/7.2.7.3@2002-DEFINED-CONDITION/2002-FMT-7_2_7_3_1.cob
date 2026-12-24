      *>--- conformance-case
      *> id: 2002-FMT-7_2_7_3_1
      *> rules: [2002-FMT-7.2.7.3.1,
      *>    2014-FMT-7.3.7.3.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.7.3.1 (Defined condition). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE DEFTEST-VAR-A AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFTEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF DEFTEST-VAR-A IS DEFINED
           DISPLAY "A IS DEFINED"
       >>ELSE
           DISPLAY "A IS UNDEFINED"
       >>END-IF
       >>IF DEFTEST-VAR-ZQ IS NOT DEFINED
           DISPLAY "ZQ IS NOT DEFINED"
       >>ELSE
           DISPLAY "ZQ IS DEFINED"
       >>END-IF
       >>IF DEFTEST-VAR-A IS NOT DEFINED
           DISPLAY "WRONG"
       >>ELSE
           DISPLAY "NOT A IS FALSE"
       >>END-IF
           STOP RUN.
