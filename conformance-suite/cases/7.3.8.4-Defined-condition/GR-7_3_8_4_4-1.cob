      *>--- conformance-case
      *> id: GR-7_3_8_4_4-1
      *> rules: [GR-7.3.8.4.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.8.4.4 GR1 (Defined condition). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFCOND.
       PROCEDURE DIVISION.
       >>DEFINE MYVAR AS 1
       >>IF MYVAR IS DEFINED
           DISPLAY "MYVAR DEFINED"
       >>ELSE
           DISPLAY "MYVAR NOT DEFINED"
       >>END-IF
       >>IF OTHERVAR IS DEFINED
           DISPLAY "OTHERVAR DEFINED"
       >>ELSE
           DISPLAY "OTHERVAR NOT DEFINED"
       >>END-IF
           STOP RUN.
