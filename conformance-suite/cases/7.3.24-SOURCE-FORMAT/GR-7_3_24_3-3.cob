      *>--- conformance-case
      *> id: GR-7_3_24_3-3
      *> rules: [GR-7.3.24.3-3]
      *> accept: {from: 2023}
      *> files: [LIBTXT.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.24.3 GR3 (SOURCE FORMAT directive). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.3.24.3 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CPYFMT.
000300 PROCEDURE DIVISION.
000400 MAIN-PARA.
000500     DISPLAY "MAIN FIXED"
       >>SOURCE FORMAT IS FREE
COPY LIBTXT.
>>SOURCE FORMAT IS FIXED
000900     DISPLAY "DONE"
001000     STOP RUN.
