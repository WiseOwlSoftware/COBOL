      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_66
      *> rules: [2002-GR-14.5.12.1.5-T14.66, 2014-GR-14.9.4.3-3,
      *>    GR-14.9.4.4-3, 2002-GR-14.8.4.3-3, GR-14.6.13.1.6-T13.102]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 66 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-PROGRAM-RECURSIVE-CALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       PROCEDURE DIVISION.
           DISPLAY "START"
           CALL "P2"
           DISPLAY "BACK IN P1"
           STOP RUN.
       END PROGRAM P1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2.
       PROCEDURE DIVISION.
           DISPLAY "IN P2"
           CALL "P1"
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM P2.
