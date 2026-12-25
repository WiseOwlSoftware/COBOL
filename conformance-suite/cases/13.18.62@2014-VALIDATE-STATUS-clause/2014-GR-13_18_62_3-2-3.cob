      *>--- conformance-case
      *> id: 2014-GR-13_18_62_3-2-3
      *> rules: [2014-GR-13.18.62.3-2, 2002-GR-13.16.60.3-2,
      *>    GR-13.18.62.4-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.62.3 GR2 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The ERROR phrases have no ON phrase, so each takes effect "when
      *> the associated internal indicator of the data item referenced
      *> by identifier-2 is not set to its initial valid value": A is
      *> invalid on format (X) and B on content (5), so E1 and E2 are
      *> E. C is valid, so E3 is initialized (GR6). A compiler that
      *> takes ERROR alone for ERROR ON FORMAT leaves E2 a space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R4203.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
          05 B PIC 9.
             88 B-BAD VALUE 5 IS INVALID.
          05 C PIC 9.
       01 S.
          05 E1 PIC X VALIDATE-STATUS "E"
               WHEN ERROR
               FOR A.
          05 E2 PIC X VALIDATE-STATUS "E"
               WHEN ERROR
               FOR B.
          05 E3 PIC X VALIDATE-STATUS "E"
               WHEN ERROR
               FOR C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "X51" TO REC
           MOVE "---" TO S
           VALIDATE REC
           DISPLAY "[" S "]"
           STOP RUN.
