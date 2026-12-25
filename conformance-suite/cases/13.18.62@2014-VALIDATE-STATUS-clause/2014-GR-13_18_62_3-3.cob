      *>--- conformance-case
      *> id: 2014-GR-13_18_62_3-3
      *> rules: [2014-GR-13.18.62.3-3, 2002-GR-13.16.60.3-3,
      *>    GR-13.18.62.4-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.62.3 GR3 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> "if the ON phrase is specified, when the associated internal
      *> indicator of the item referenced by identifier-2 is not set to
      *> the value or one of the values corresponding to the stage of
      *> validation specified in the ON phrase" (GR3 b).
      *> A holds "X", invalid on format; B holds 5, invalid on content
      *> (its level 88 entry); C is valid.
      *> NO ERROR ON FORMAT CONTENT names both stages, so N1 and N2 are
      *> initialized (GR6) and N3 takes "N". Fails if only the first or
      *> only the last stage of the phrase counts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R4205.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
          05 B PIC 9.
             88 B-BAD VALUE 5 IS INVALID.
          05 C PIC 9.
       01 S.
          05 N1 PIC X VALIDATE-STATUS "N"
               WHEN NO ERROR ON FORMAT CONTENT
               FOR A.
          05 N2 PIC X VALIDATE-STATUS "N"
               WHEN NO ERROR ON FORMAT CONTENT
               FOR B.
          05 N3 PIC X VALIDATE-STATUS "N"
               WHEN NO ERROR ON FORMAT CONTENT
               FOR C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "X51" TO REC
           MOVE "---" TO S
           VALIDATE REC
           DISPLAY "[" S "]"
           STOP RUN.
