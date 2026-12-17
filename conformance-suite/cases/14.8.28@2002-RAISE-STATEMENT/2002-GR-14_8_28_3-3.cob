      *>--- conformance-case
      *> id: 2002-GR-14_8_28_3-3
      *> rules: [2002-GR-14.8.28.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.28.3 GR3 (RAISE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RAISETST.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE"
           RAISE EXCEPTION EC-I-O-AT-END
           DISPLAY "AFTER"
           STOP RUN.
