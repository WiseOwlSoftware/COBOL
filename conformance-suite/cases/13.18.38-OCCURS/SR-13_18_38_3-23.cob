      *>--- conformance-case
      *> id: SR-13_18_38_3-23
      *> rules: [SR-13.18.38.3-23]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.38.3 SR23 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CREC CONSTANT RECORD.
           05  CTAB OCCURS 3 TIMES.
               10  CELT PIC X(2) VALUE "AB".
           05  CEND PIC X(1) VALUE "Z".
       PROCEDURE DIVISION.
           DISPLAY CREC
           DISPLAY CELT (2)
           DISPLAY CEND
           STOP RUN.
