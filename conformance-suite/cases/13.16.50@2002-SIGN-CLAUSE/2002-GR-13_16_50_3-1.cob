      *>--- conformance-case
      *> id: 2002-GR-13_16_50_3-1
      *> rules: [2002-GR-13.16.50.3-1, 2014-GR-13.18.52.3-1,
      *>    GR-13.18.52.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> C: the clause applies to each signed numeric item of the group,
      *> not to the first alone.
      *> §2002:13.16.50.3 GR1 (SIGN clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP SIGN IS LEADING SEPARATE CHARACTER.
           05  A    PIC S999 VALUE -12.
           05  B    PIC 999  VALUE 5.
           05  C    PIC S99  VALUE -7.
       PROCEDURE DIVISION.
           DISPLAY GRP
           STOP RUN.
