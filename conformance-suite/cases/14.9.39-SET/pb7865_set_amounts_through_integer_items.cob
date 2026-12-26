      *>--- conformance-case
      *> id: pb7865_set_amounts_through_integer_items
      *> rules: [GR-14.9.39.4-2, GR-14.9.39.4-3, GR-14.9.39.4-4,
      *>     2014-GR-14.9.35.3-2, 2014-GR-14.9.35.3-3,
      *>     2014-GR-14.9.35.3-4, 2014-SR-13.18.38.2-32, 2014-GR-14.9.35.3-30,
      *>    GR-14.9.39.4-30]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> kb/Work PB7865. The conforming side of the pb7865 refusals.
      *> SET IX TO IY and SET IX TO IDX send index-name-2 and
      *> identifier-2. Every other amount is an arithmetic expression,
      *> so the occurrence number passes through N, an integer item.
      *> Line 1: IX is IY's 4. Line 2: IX is 4 from IDX. Line 3: N + 1
      *> is 5. Line 4: UP BY N - 3 gives 6. Line 5: the capacity is N,
      *> 4. Line 6: UP BY N + 1 gives 9. Line 7: DOWN BY N - 1 gives 6;
      *> 9 - N - 1, the expression taken without its parentheses, is 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7865K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 2 TO 9
             INDEXED BY IX IY.
       01 IDX USAGE INDEX.
       01 N PIC 9.
       01 R PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IY TO 4
           SET IDX TO IY
           SET N TO IY
           SET IX TO IY
           PERFORM SHOW-IX
           SET IX TO IDX
           PERFORM SHOW-IX
           SET IX TO N + 1
           PERFORM SHOW-IX
           SET IX UP BY N - 3
           PERFORM SHOW-IX
           SET CAP TO N
           MOVE CAP TO R
           MOVE R TO R-E
           DISPLAY R-E
           SET CAP UP BY N + 1
           MOVE CAP TO R
           MOVE R TO R-E
           DISPLAY R-E
           SET CAP DOWN BY N - 1
           MOVE CAP TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
       SHOW-IX.
           SET R TO IX
           MOVE R TO R-E
           DISPLAY R-E.
