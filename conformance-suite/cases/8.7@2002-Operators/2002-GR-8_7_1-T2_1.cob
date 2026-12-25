      *>--- conformance-case
      *> id: 2002-GR-8_7_1-T2_1
      *> rules: [2002-GR-8.7.1-T2.1, 2014-GR-8.7.1-T1,
      *>    2014-SR-8.3.1.1.3.1-2, 2002-SR-8.3.1.1.3.1-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.7.1 Table 2 row 1 (Operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPLUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) VALUE -5.
       01 R PIC S9(3) VALUE 0.
       01 E PIC -ZZ9.
       PROCEDURE DIVISION.
           COMPUTE R = + A
           MOVE R TO E
           DISPLAY E
           COMPUTE R = + (2 - 7) * 3
           MOVE R TO E
           DISPLAY E
           COMPUTE R = + 4
           MOVE R TO E
           DISPLAY E
           STOP RUN.
