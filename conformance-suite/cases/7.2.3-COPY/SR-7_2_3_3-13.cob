      *>--- conformance-case
      *> id: SR-7_2_3_3-13
      *> rules: [SR-7.2.3.3-13, 2014-SR-7.2.2.2-15]
      *> accept: {from: 2014}
      *> files: [PART.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR13 (COPY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if a partial word that is a COBOL word and no literal is
      *> refused, or is not replaced: WS-NAME and WS-NUM are not
      *> defined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYPW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY PART REPLACING LEADING ==XX== BY ==WS==.
       01  W-NUM-X PIC X(2).
       PROCEDURE DIVISION.
           DISPLAY WS-NAME
           MOVE WS-NUM TO W-NUM-X
           DISPLAY W-NUM-X
           STOP RUN.
