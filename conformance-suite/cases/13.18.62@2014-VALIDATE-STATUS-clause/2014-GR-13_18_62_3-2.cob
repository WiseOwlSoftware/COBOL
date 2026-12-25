      *>--- conformance-case
      *> id: 2014-GR-13_18_62_3-2
      *> rules: [2014-GR-13.18.62.3-2, 2014-FMT-13.18.62.1,
      *>    2002-GR-13.16.60.3-2, GR-13.18.62.4-2, 2002-FMT-13.16.60.1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.62.3 GR2 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> "if the ON phrase is specified, when the associated internal
      *> indicator of the item referenced by identifier-2 is set to the
      *> value or one of the values corresponding to the stage of
      *> validation specified in the ON phrase" (GR2 b).
      *> A holds "X", invalid on format; B holds 5, invalid on content
      *> (its level 88 entry); C is valid.
      *> ON FORMAT CONTENT names both stages, so E1 and E2 take "E" and
      *> E3 is initialized (GR6). Fails if only the first or only the
      *> last stage of the phrase counts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R4202.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
          05 B PIC 9.
             88 B-BAD VALUE 5 IS INVALID.
          05 C PIC 9.
       01 S.
          05 E1 PIC X VALIDATE-STATUS "E"
               WHEN ERROR ON FORMAT CONTENT
               FOR A.
          05 E2 PIC X VALIDATE-STATUS "E"
               WHEN ERROR ON FORMAT CONTENT
               FOR B.
          05 E3 PIC X VALIDATE-STATUS "E"
               WHEN ERROR ON FORMAT CONTENT
               FOR C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "X51" TO REC
           MOVE "---" TO S
           VALIDATE REC
           DISPLAY "[" S "]"
           STOP RUN.
