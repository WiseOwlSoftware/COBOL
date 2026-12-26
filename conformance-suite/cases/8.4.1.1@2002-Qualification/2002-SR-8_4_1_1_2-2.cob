      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1_2-2
      *> rules: [2002-SR-8.4.1.1.2-2, 2014-SR-8.4.1.1.2-2,
      *>    2014-SR-8.4.1.1.2-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.1.2 SR2 (Qualification). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A.
           05 GRP-B.
               10 FLD-C PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY FLD-C
           DISPLAY FLD-C OF GRP-B
           DISPLAY FLD-C IN REC-A
           DISPLAY FLD-C OF GRP-B OF REC-A
           STOP RUN.
