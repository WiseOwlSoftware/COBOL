      *>--- conformance-case
      *> id: GR-14_6_8_2-5
      *> rules: [GR-14.6.8.2-5, 2014-GR-14.6.8.1-5, GR-14.6.8.1-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.6.8.2 GR5 (Alignment and transfer of data into data
      *> items). An output test: the program must translate and run at
      *> 2023 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEDALIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC  PIC 9(5)V99 VALUE 1234.56.
       01 SRC2 PIC 9V99 VALUE 0.05.
       01 ED1  PIC ZZ,ZZ9.99.
       01 ED2  PIC Z9.9.
       01 ED3  PIC 9(6).999.
       01 ED4  PIC ZZZ9.9.
       PROCEDURE DIVISION.
           MOVE SRC TO ED1
           MOVE SRC TO ED2
           MOVE SRC TO ED3
           MOVE SRC2 TO ED4
           DISPLAY "[" ED1 "]"
           DISPLAY "[" ED2 "]"
           DISPLAY "[" ED3 "]"
           DISPLAY "[" ED4 "]"
           STOP RUN.
