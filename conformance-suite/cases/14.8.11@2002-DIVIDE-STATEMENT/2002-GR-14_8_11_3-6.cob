      *>--- conformance-case
      *> id: 2002-GR-14_8_11_3-6
      *> rules: [2002-GR-14.8.11.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.11.3 GR6 (DIVIDE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVREM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC 9 VALUE 1.
       01 TBL.
          05 T PIC 9 OCCURS 5 TIMES.
       PROCEDURE DIVISION.
           MOVE ZEROS TO TBL.
           DIVIDE 7 INTO 23 GIVING Q REMAINDER T (Q).
           DISPLAY "Q=" Q.
           DISPLAY "T1=" T (1).
           DISPLAY "T3=" T (3).
           STOP RUN.
