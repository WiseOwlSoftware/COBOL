      *>--- conformance-case
      *> id: 2002-GR-13_16_39_3-5
      *> rules: [2002-GR-13.16.39.3-5, 2014-GR-13.18.41.3-1,
      *>    2014-GR-13.18.41.3-4, 2014-GR-13.18.41.3-5,
      *>    2014-FMT-13.18.41.1, 2002-FMT-13.14.1, 2002-FMT-13.16.39.1,
      *>    2002-GR-13.16.39.3-4, 2002-GR-13.16.39.3-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.39.3 GR5 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRESWHEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC X(3) VALUE "OLD".
       01 D2 PIC X(3) VALUE "OLD".
       01 REC.
          05 FLAG PIC X.
          05 F1 PIC X(3) PRESENT WHEN FLAG = "Y"
                DESTINATION IS D1.
          05 F2 PIC X(3) PRESENT WHEN FLAG = "N"
                DESTINATION IS D2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "YABCDEF" TO REC
           VALIDATE REC
           DISPLAY D1
           DISPLAY D2
           MOVE "NGHIJKL" TO REC
           VALIDATE REC
           DISPLAY D1
           DISPLAY D2
           STOP RUN.
