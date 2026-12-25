      *>--- conformance-case
      *> id: SR-7_2_3_3-11
      *> rules: [SR-7.2.3.3-11, 2014-SR-7.2.2.2-13, GR-7.2.3.4-8]
      *> accept: {from: 2014}
      *> files: [REC.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR11 (COPY statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYLEAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY REC REPLACING LEADING ==PRE== BY ==NEW==.
       01  NEW-A-E PIC X(3).
       01  NEW-B-E PIC X(3).
       PROCEDURE DIVISION.
           MOVE NEW-A TO NEW-A-E
           DISPLAY NEW-A-E
           MOVE NEW-B TO NEW-B-E
           DISPLAY NEW-B-E
           STOP RUN.
