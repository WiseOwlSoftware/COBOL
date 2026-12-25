      *>--- conformance-case
      *> id: GR-7_2_3_4-10
      *> rules: [GR-7.2.3.4-10, 2014-GR-7.2.2.3-11, SR-8.3.2.4.2-2]
      *> accept: {from: 2014}
      *> files: [CPYLIB2.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.4 GR10 (COPY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:7.2.3.4 GR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYREP2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPYLIB2 REPLACING ==AAA== BY ==BBB==.
       PROCEDURE DIVISION.
           DISPLAY BBB
           DISPLAY CCC
           STOP RUN.
