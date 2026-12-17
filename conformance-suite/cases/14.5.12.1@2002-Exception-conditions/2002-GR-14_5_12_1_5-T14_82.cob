      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_82
      *> rules: [2002-GR-14.5.12.1.5-T14.82]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 82 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-COLUMN-OVERLAP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECRCO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "EC-REPORT-COLUMN-OVERLAP OK".
           STOP RUN.
