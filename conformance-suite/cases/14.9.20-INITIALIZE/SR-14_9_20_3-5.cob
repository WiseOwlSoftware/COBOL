      *>--- conformance-case
      *> id: SR-14_9_20_3-5
      *> rules: [SR-14.9.20.3-5, 2014-FMT-13.16.1, 2014-SR-14.9.19.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.3 SR5 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITREN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A           PIC X(3) VALUE "ABC".
           05  B           PIC 9(3) VALUE 123.
           05  C           PIC X(2) VALUE "ZZ".
       66  AB RENAMES A THRU B.
       01  B-E PIC ZZ9.
       PROCEDURE DIVISION.
           INITIALIZE REC
           MOVE B TO B-E
           DISPLAY "[" A "]" B-E "[" C "]"
           DISPLAY "[" AB "]"
           STOP RUN.
