      *>--- conformance-case
      *> id: 2002-GR-8_7_1-T2_2
      *> rules: [2002-GR-8.7.1-T2.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.1 Table 2 row 2 (Operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNMIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(3) VALUE 5.
       01 B PIC S9(3) VALUE -7.
       01 R PIC S9(3).
       01 E PIC -999.
       PROCEDURE DIVISION.
           COMPUTE R = - A
           MOVE R TO E
           DISPLAY E
           COMPUTE R = - B
           MOVE R TO E
           DISPLAY E
           COMPUTE R = - A + 2
           MOVE R TO E
           DISPLAY E
           COMPUTE R = - (A * B)
           MOVE R TO E
           DISPLAY E
           STOP RUN.
