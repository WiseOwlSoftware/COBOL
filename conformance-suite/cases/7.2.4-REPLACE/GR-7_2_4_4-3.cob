      *>--- conformance-case
      *> id: GR-7_2_4_4-3
      *> rules: [GR-7.2.4.4-3, 2014-GR-7.2.3.3-3, GR-7.2.4.4-5,
      *>    2014-GR-7.2.3.3-5]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.4 GR3 (REPLACE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AAONE PIC X(3) VALUE "AAA".
       01  BBONE PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           REPLACE LEADING ==AA== BY ==BB==.
           DISPLAY AAONE
           REPLACE OFF.
           DISPLAY AAONE
           STOP RUN.
