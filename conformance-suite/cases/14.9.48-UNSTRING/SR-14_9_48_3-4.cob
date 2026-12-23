      *>--- conformance-case
      *> id: SR-14_9_48_3-4
      *> rules: [SR-14.9.48.3-4, 2014-SR-14.9.44.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.48.3 SR4 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTR4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(9) VALUE "12,AB,CDE".
       01 N   PIC 9(4).
       01 X   PIC X(4).
       01 Y   PIC A(3).
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           UNSTRING SRC DELIMITED BY ","
               INTO N X Y
           END-UNSTRING
           MOVE N TO N-E
           DISPLAY N-E
           DISPLAY "[" X "]"
           DISPLAY "[" Y "]"
           STOP RUN.
