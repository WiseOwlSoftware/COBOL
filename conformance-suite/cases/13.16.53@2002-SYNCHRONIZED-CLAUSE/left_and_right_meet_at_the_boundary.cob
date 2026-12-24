      *>--- conformance-case
      *> id: left_and_right_meet_at_the_boundary
      *> rules: [GR-13.18.55.4-4, GR-13.18.55.4-5, 2002-GR-13.16.53.3-3,
      *>    2002-GR-13.16.53.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.53.3: where a natural boundary lies is the
      *> implementor's; that a RIGHT item ends on its right byte
      *> (GR4) and a LEFT item begins at its left byte (GR3) is
      *> not. Implicit filler is generated only before a
      *> synchronized item that has no boundary there (GR8b), and
      *> display items are not aligned by themselves (GR9).
      *> G1: after ABC, SYNC RIGHT, comes an ordinary item DEF:
      *> nothing can lie between them, so ABCDEF is in the group
      *> once.
      *> G2: ABC, SYNC RIGHT, ends one boundary, and DEF, SYNC
      *> LEFT, of the same description begins the next: ABCDEF is
      *> in the group once.
      *> With a boundary of two or more bytes an item placed at the
      *> other side leaves an unused byte between them, and the
      *> count is 0. The limit: with a boundary at every byte both
      *> sides meet in every byte, so an implementation that has a
      *> wider boundary and ignores the clause for display items
      *> passes as one that has a boundary at every byte does.
      *> §2023:13.18.55.4 GR4 and GR5 say the same as §2002 GR3 and GR4.
      *> Fails if SYNCHRONIZED RIGHT leaves an unused byte after the
      *> item, or LEFT one before it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCADJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  G1-F PIC X.
           05  G1-A PIC X(3) SYNC RIGHT.
           05  G1-B PIC X(3).
       01  G2.
           05  G2-A PIC X(3) SYNCHRONIZED RIGHT.
           05  G2-B PIC X(3) SYNCHRONIZED LEFT.
       01  N PIC 9 VALUE 0.
       01  N-X PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SPACES TO G1 G2
           MOVE "P" TO G1-F
           MOVE "ABC" TO G1-A G2-A
           MOVE "DEF" TO G1-B G2-B
           INSPECT G1 TALLYING N FOR ALL "ABCDEF"
           MOVE N TO N-X
           DISPLAY "AFTER RIGHT " N-X
           MOVE 0 TO N
           INSPECT G2 TALLYING N FOR ALL "ABCDEF"
           MOVE N TO N-X
           DISPLAY "RIGHT THEN LEFT " N-X
           STOP RUN.
