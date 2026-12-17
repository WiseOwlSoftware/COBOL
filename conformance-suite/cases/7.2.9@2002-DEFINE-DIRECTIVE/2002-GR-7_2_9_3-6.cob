      *>--- conformance-case
      *> id: 2002-GR-7_2_9_3-6
      *> rules: [2002-GR-7.2.9.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.9.3 GR6 (DEFINE directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFTEST.
       >>DEFINE CVAR AS 2 + 3 * 4
       PROCEDURE DIVISION.
       >>IF CVAR = 14
           DISPLAY "FOURTEEN"
       >>ELSE
           DISPLAY "OTHER"
       >>END-IF
           STOP RUN.
