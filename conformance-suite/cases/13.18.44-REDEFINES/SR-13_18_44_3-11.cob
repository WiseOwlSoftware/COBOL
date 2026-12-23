      *>--- conformance-case
      *> id: SR-13_18_44_3-11
      *> rules: [SR-13.18.44.3-11, 2014-SR-13.18.44.2-11,
      *>    2014-GR-13.18.44.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR11 (REDEFINES clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEF01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A.
          05 A-PART PIC X(4) VALUE "1234".
       01 REC-B REDEFINES REC-A.
          05 B-ALPHA PIC X(4).
          05 B-NUM REDEFINES B-ALPHA PIC 9(4).
       01  B-NUM-E PIC ZZZ9.
       PROCEDURE DIVISION.
           DISPLAY B-ALPHA
           MOVE B-NUM TO B-NUM-E
           DISPLAY B-NUM-E
           ADD 1 TO B-NUM
           DISPLAY A-PART
           DISPLAY B-ALPHA
           STOP RUN.
