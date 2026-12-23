      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_11-p1
      *> rules: [2002-GR-8.3.1.1.1.11-p1, 2014-GR-8.3.1.1.1.11-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1.11 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXNAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1-AREA VALUE "AABBCC".
           05  T1 OCCURS 3 TIMES INDEXED BY I1.
               10  E1      PIC XX.
       01  T2-AREA VALUE "XXYYZZ".
           05  T2 OCCURS 3 TIMES INDEXED BY I2.
               10  E2      PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET I1 TO 3
           SET I2 TO 1
           DISPLAY E1 (I1)
           DISPLAY E2 (I2)
           STOP RUN.
