      *>--- conformance-case
      *> id: 2002-GR-6-2
      *> rules: [2002-GR-6-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6 GR2 (Reference format). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FIXFRM.
000300 PROCEDURE DIVISION.
000400     DISPLAY "HELLO".                                             ZZZZZZZZ
000500     STOP RUN.
000600 END PROGRAM FIXFRM.
