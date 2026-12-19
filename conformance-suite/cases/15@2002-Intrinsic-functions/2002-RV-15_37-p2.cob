      *>--- conformance-case
      *> id: 2002-RV-15_37-p2
      *> rules: [2002-RV-15.37-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.37 p2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> INTEGER-OF-DAY (1601003) is 3 and the function is of type
      *> integer, but the test DISPLAYs N, an unedited numeric item,
      *> which the portability rules forbid; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-ED PIC Z(6)9.
       01 TAB.
          05 ELT PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           MOVE "ABC" TO TAB
           MOVE FUNCTION INTEGER-OF-DAY (1601003) TO N-ED
           DISPLAY N-ED
           DISPLAY ELT (FUNCTION INTEGER-OF-DAY (1601002))
           DISPLAY TAB (FUNCTION INTEGER-OF-DAY (1601003):1)
           STOP RUN.
