      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_53
      *> rules: [2002-GR-14.5.12.1.5-T14.53, 2014-GR-14.6.12.1.5-T14.64]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 53 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ORDER-IMP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDIMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY W-X
           STOP RUN.
