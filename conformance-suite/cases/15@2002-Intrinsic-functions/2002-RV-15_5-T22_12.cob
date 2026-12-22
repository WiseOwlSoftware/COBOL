      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_12
      *> rules: [2002-RV-15.5-T22.12, 2014-RV-15.6-T22.13,
      *>    2014-RV-15.6-T22.36]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.5 Table 22 row 12 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOITEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC 9(8).
       01  WS-D-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-D = FUNCTION DATE-OF-INTEGER(1)
           MOVE WS-D TO WS-D-E
           DISPLAY WS-D-E
           COMPUTE WS-D = FUNCTION DATE-OF-INTEGER(366)
           MOVE WS-D TO WS-D-E
           DISPLAY WS-D-E
           COMPUTE WS-D = FUNCTION DATE-OF-INTEGER(
               FUNCTION INTEGER-OF-DATE(20000228) + 1)
           MOVE WS-D TO WS-D-E
           DISPLAY WS-D-E
           STOP RUN.
