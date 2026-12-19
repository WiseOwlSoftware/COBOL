      *>--- conformance-case
      *> id: 2002-GR-13_16_16_3-3
      *> rules: [2002-GR-13.16.16.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.16.3 GR3 (DEFAULT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFNONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  A-X   PIC X(3) VALUE "ABC".
           05  A-N   PIC 9(3) VALUE 5.
           05  B-X   PIC X(3) VALUE "DEF" DEFAULT NONE.
           05  B-N   PIC 9(3) VALUE 7 DEFAULT NONE.
       01  A-N-E PIC ZZ9.
       01  B-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "XYZ" TO A-X
           MOVE 123 TO A-N
           MOVE "QRS" TO B-X
           MOVE 456 TO B-N
           INITIALIZE GRP THEN TO DEFAULT
           DISPLAY "[" A-X "]"
           MOVE A-N TO A-N-E
           DISPLAY A-N-E
           DISPLAY "[" B-X "]"
           MOVE B-N TO B-N-E
           DISPLAY B-N-E
           STOP RUN.
