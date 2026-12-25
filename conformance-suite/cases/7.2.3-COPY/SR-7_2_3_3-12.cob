      *>--- conformance-case
      *> id: SR-7_2_3_3-12
      *> rules: [SR-7.2.3.3-12, SR-7.2.2.4-p1, 2014-SR-7.2.2.2-14,
      *>    2014-SR-7.2.1.3-p1]
      *> accept: {from: 2014}
      *> files: [CPY12A.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR12 (COPY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYPART.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPY12A REPLACING LEADING ==PRE-== BY ==NEW-==.
       COPY CPY12A REPLACING LEADING ==PRE-== BY ====.
       01  NEW-FLD-E PIC X(5).
       01  FLD-E PIC X(5).
       PROCEDURE DIVISION.
           MOVE NEW-FLD TO NEW-FLD-E
           DISPLAY NEW-FLD-E
           MOVE FLD TO FLD-E
           DISPLAY FLD-E
           STOP RUN.
