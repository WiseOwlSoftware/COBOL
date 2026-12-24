      *>--- conformance-case
      *> id: 2002-GR-13_16_27_3-2
      *> rules: [GR-13.18.29.4-2, 2002-GR-13.16.27.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.27.3 GR2 (GROUP-USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.29.4 GR2 keeps the rule: NG is filled with national
      *> spaces, which INSPECT counts as national characters. Fails if
      *> the group is moved to or inspected as an alphanumeric one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 N1 PIC N(3).
          05 N2 PIC N(3).
       01 CNT PIC 99 VALUE 0.
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE N"AB" TO NG.
           INSPECT NG TALLYING CNT FOR ALL N" ".
           MOVE CNT TO CNT-E
           DISPLAY CNT-E.
           MOVE 0 TO CNT.
           INSPECT N2 TALLYING CNT FOR ALL N" ".
           MOVE CNT TO CNT-E
           DISPLAY CNT-E.
           STOP RUN.
