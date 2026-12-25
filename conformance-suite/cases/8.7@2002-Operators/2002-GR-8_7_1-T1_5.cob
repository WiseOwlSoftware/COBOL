      *>--- conformance-case
      *> id: 2002-GR-8_7_1-T1_5
      *> rules: [2002-GR-8.7.1-T1.5, 2014-GR-8.7.1-T1,
      *>    2014-SR-8.3.1.1.3.1-2, 2002-SR-8.3.1.1.3.1-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.7.1 Table 1 row 5 (Operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A        PIC 9(3) VALUE 2.
       01  B        PIC 9(3) VALUE 3.
       01  R        PIC 9(3) VALUE 0.
       01  R-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A ** B
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = B ** A
           MOVE R TO R-E
           DISPLAY R-E
           COMPUTE R = A * B ** A
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
