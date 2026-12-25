      *>--- conformance-case
      *> id: pb7235-default-read-in-table-all
      *> rules: [GR-13.18.17.4-1, GR-13.18.17.4-2, GR-13.18.17.4-3,
      *>    GR-14.9.50.4-6, GR-13.18.31.4-3, 2014-FMT-15.81.1,
      *>    2014-GR-13.18.17.3-1, 2014-GR-13.18.17.3-2,
      *>    2014-GR-13.18.31.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> An INVALID clause's condition reads elements of the operand
      *> through a table(ALL) function argument. ALL is "as if each
      *> table element associated with that subscript position were
      *> specified" (§2023:15.3 AR14), so each element is a reference to
      *> that data item, and where stage one established its default
      *> the reference "uses the default value rather than the actual
      *> content of the item" (§2023:13.18.17.4 GR1). An element of
      *> PIC 9 holding a space is invalid on format (GR1a); its
      *> default is literal-1 (GR2): V 4, W 9, U 5.
      *>   F  INVALID WHEN SUM (V (ALL)) > 7
      *>   G  INVALID WHEN SUM (U (ALL)) > 9, U OCCURS DEPENDING ON CNT
      *>   Z  INVALID WHEN MAX (W (ALL, ALL)) > 8, at each occurrence
      *>      of T (§2023:13.18.31.4 GR3)
      *> MSGS: MV (3) F or V by V's format, MF, MG, MZ (2) R or V
      *> (§2023:13.18.62.4 GR2, GR3); "*" unchanged.
      *> Run 1 VALIDATE R: V 1 4 3, sum 8: F; U 1 5, sum 6: G valid;
      *>  W 6 9 2 3, max 9: both Z. [VFVRVRR]
      *> Run 2 VALIDATE R: V 1 2 3, sum 6; U 1 5 4, sum 10: G;
      *>  W 6 1 2 3, max 6. [VVVVRVV]
      *> Run 3 VALIDATE T (2): only T (2)'s elements are processed, so
      *>  only MZ (2) changes (§2023:13.18.62.4 GR1); W 1 2 9 3, max 9:
      *>  Z (2) invalid on relation. [******R]
      *> Runs 4 and 5 VALIDATE R2: Y reads X (ALL) (1:1), each element's
      *>  reference modification of the value read (§2023:8.4.3.3.4
      *>  GR5): X 1 7, max "7": Y invalid [R]; X 1 2, max "2" [V].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235TA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 V PIC 9 OCCURS 3 DEFAULT 4.
          05 F PIC 9 INVALID WHEN FUNCTION SUM (V (ALL)) > 7.
          05 G PIC 9 INVALID WHEN FUNCTION SUM (U (ALL)) > 9.
          05 T OCCURS 2.
             10 W PIC 9 OCCURS 2 DEFAULT 9.
             10 Z PIC 9 INVALID WHEN FUNCTION MAX (W (ALL, ALL)) > 8.
          05 CNT PIC 9.
          05 U PIC 9 OCCURS 1 TO 4 DEPENDING ON CNT DEFAULT 5.
       01 R2.
          05 X PIC 9 OCCURS 2 DEFAULT 7.
          05 Y PIC X INVALID WHEN FUNCTION MAX (X (ALL) (1:1)) = "7".
       01 MY PIC X VALIDATE-STATUS "R" WHEN ERROR ON RELATION FOR Y
                   VALIDATE-STATUS "V" WHEN NO ERROR FOR Y.
       01 MSGS.
          05 MV PIC X OCCURS 3
                      VALIDATE-STATUS "F" WHEN ERROR ON FORMAT FOR V
                      VALIDATE-STATUS "V" WHEN NO ERROR FOR V.
          05 MF PIC X VALIDATE-STATUS "R" WHEN ERROR ON RELATION FOR F
                      VALIDATE-STATUS "V" WHEN NO ERROR FOR F.
          05 MG PIC X VALIDATE-STATUS "R" WHEN ERROR ON RELATION FOR G
                      VALIDATE-STATUS "V" WHEN NO ERROR FOR G.
          05 MZ PIC X OCCURS 2
                      VALIDATE-STATUS "R" WHEN ERROR ON RELATION FOR Z
                      VALIDATE-STATUS "V" WHEN NO ERROR FOR Z.
       PROCEDURE DIVISION.
           MOVE 4 TO CNT
           MOVE "1 3116 123141   " TO R
           MOVE 2 TO CNT
           MOVE ALL "*" TO MSGS
           VALIDATE R
           DISPLAY "[" MSGS "]"
           MOVE 4 TO CNT
           MOVE "1231161123141 4 " TO R
           MOVE 3 TO CNT
           MOVE ALL "*" TO MSGS
           VALIDATE R
           DISPLAY "[" MSGS "]"
           MOVE 4 TO CNT
           MOVE "12311121 3141   " TO R
           MOVE 1 TO CNT
           MOVE ALL "*" TO MSGS
           VALIDATE T (2)
           DISPLAY "[" MSGS "]"
           MOVE "1 A" TO R2
           MOVE "*" TO MY
           VALIDATE R2
           DISPLAY "[" MY "]"
           MOVE "12A" TO R2
           MOVE "*" TO MY
           VALIDATE R2
           DISPLAY "[" MY "]"
           STOP RUN.
