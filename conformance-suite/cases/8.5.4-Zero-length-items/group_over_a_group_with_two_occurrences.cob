      *>--- conformance-case
      *> id: group_over_a_group_with_two_occurrences
      *> rules: [2002-GR-8.5.4-2, 2014-GR-8.5.4-2, GR-8.5.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.4 GR2 (§2014:8.5.4 GR2, §2002:8.5.4 GR2): a group is
      *> a zero-length item when it is "A group data item containing
      *> only a subordinate zero-length item." The table of INNER may
      *> have no occurrence, but here it has two: INNER is no
      *> zero-length item, so OUTER, that contains only INNER, is none
      *> either. It has the two characters AB, and R gets them and a
      *> space.
      *> Fails if a group over a group of minimum length zero is always
      *> taken for a zero-length item: [] and [ ].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZLGRPOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  R PIC X(3) VALUE "XYZ".
       01  REC.
           05  OUTER.
               10  INNER.
                   15  ITM PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 2 TO N
           MOVE "AB" TO OUTER
           DISPLAY "[" OUTER "]"
           MOVE OUTER TO R
           DISPLAY "[" R "]"
           STOP RUN.
