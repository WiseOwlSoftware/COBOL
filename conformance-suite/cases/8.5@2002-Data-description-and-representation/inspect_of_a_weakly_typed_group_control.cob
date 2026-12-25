      *>--- conformance-case
      *> id: inspect_of_a_weakly_typed_group_control
      *> rules: [2002-GR-8.5.2-p2, 2014-GR-8.5.2-p2, 2002-GR-8.5.3-p3,
      *>    2014-GR-8.5.3-p3, GR-8.5.2.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-GR-8_5_2-p2-2: T has no STRONG phrase,
      *> so the typed group R is not strongly typed and "an
      *> alphanumeric group item has class and category alphanumeric"
      *> (§2002:8.5.2, §2014:8.5.2,
      *> §2023:8.5.2.1). INSPECT takes it and counts the
      *> two As of AXA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STGINC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 TA PIC X(3).
       01 R TYPE T.
       01 N PIC 9 VALUE 0.
       01 NE PIC X.
       PROCEDURE DIVISION.
       M-P.
           MOVE "AXA" TO TA OF R
           INSPECT R TALLYING N FOR ALL "A"
           MOVE N TO NE
           DISPLAY NE
           STOP RUN.
