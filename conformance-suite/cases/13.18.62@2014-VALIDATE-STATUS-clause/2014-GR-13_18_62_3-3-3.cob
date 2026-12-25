      *>--- conformance-case
      *> id: 2014-GR-13_18_62_3-3-3
      *> rules: [GR-13.18.62.4-3, 2014-GR-13.18.62.3-3,
      *>    2002-GR-13.16.60.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.62.3 GR3 (§2002:13.16.60.3 GR3 and
      *> §2023:13.18.62.4 GR3 say the same): "The NO ERROR phrase takes
      *> effect in the following circumstances: a) if ON phrase is not
      *> specified, when the associated internal indicator of the data
      *> item referenced by identifier-2 is still set to its initial
      *> valid value".
      *> A is invalid on format and B on content, by its level 88
      *> entry, so neither N1 nor N2 receives "N"; each is set to
      *> space, for no phrase takes effect. C is valid and N3 receives
      *> "N". Fails if NO ERROR without ON takes effect for an item
      *> that is invalid at a stage after format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R4206.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9.
          05 B PIC 9.
             88 B-BAD VALUE 5 IS INVALID.
          05 C PIC 9.
       01 S.
          05 N1 PIC X VALIDATE-STATUS "N"
               WHEN NO ERROR
               FOR A.
          05 N2 PIC X VALIDATE-STATUS "N"
               WHEN NO ERROR
               FOR B.
          05 N3 PIC X VALIDATE-STATUS "N"
               WHEN NO ERROR
               FOR C.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "X51" TO REC
           MOVE "---" TO S
           VALIDATE REC
           DISPLAY "[" S "]"
           STOP RUN.
