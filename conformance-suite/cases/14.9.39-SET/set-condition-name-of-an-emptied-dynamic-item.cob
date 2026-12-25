      *>--- conformance-case
      *> id: set-condition-name-of-an-emptied-dynamic-item
      *> rules: [GR-14.9.39.4-6, GR-14.9.39.4-7, 2014-GR-14.9.35.3-6,
      *>    2014-GR-14.9.35.3-7]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR6 and GR7 (§2014:14.9.35.3 GR6 and GR7): "If
      *> the length of the conditional variable is zero, the SET
      *> statement leaves it unchanged."
      *> A dynamic-length item has the length zero after INITIALIZE
      *> (§2023:14.9.20.4 GR7) and after a MOVE of a zero-length literal
      *> (§2023:8.5.1.10.4). Each SET statement names several
      *> condition-names, and each is as a SET statement of its own
      *> (GR8): the item with a content takes the literal and the one of
      *> length zero does not.
      *> A is alphanumeric, N national, G-D subordinate to a group, E in
      *> an element of a table, V has a VALUE clause.
      *> START: V alone has a length. FULL: each has a content before the
      *> SET. EMPTY: INITIALIZE and MOVE made all but E (2) of length
      *> zero.
      *> Fails if a literal is stored in an item of length zero, or if an
      *> item with a content beside it is left out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KZD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X DYNAMIC LENGTH LIMIT IS 9.
           88  A-ON VALUE "AB" WHEN SET TO FALSE "CDE".
       01  N PIC N DYNAMIC LENGTH LIMIT IS 9.
           88  N-ON VALUE N"AB" WHEN SET TO FALSE N"CDE".
       01  V PIC X DYNAMIC LENGTH LIMIT IS 9 VALUE "vwxyz".
           88  V-ON VALUE "AB" WHEN SET TO FALSE "CDE".
       01  G.
           05  G-X PIC X VALUE "g".
           05  G-D PIC X DYNAMIC LENGTH LIMIT IS 9.
               88  G-ON VALUE "AB" WHEN SET TO FALSE "CDE".
       01  T.
           05  T-E OCCURS 2 TIMES.
               10  E PIC X DYNAMIC LENGTH LIMIT IS 9.
                   88  E-ON VALUE "AB" WHEN SET TO FALSE "CDE".
       PROCEDURE DIVISION.
       MAIN-P.
           SET A-ON N-ON V-ON G-ON E-ON (1) E-ON (2) TO TRUE.
           DISPLAY "START TRUE".
           PERFORM SHOW.
           SET A-ON N-ON V-ON G-ON E-ON (1) E-ON (2) TO FALSE.
           DISPLAY "START FALSE".
           PERFORM SHOW.
           MOVE "x" TO A G-D E (1) E (2).
           MOVE N"x" TO N.
           SET A-ON N-ON V-ON G-ON E-ON (1) E-ON (2) TO TRUE.
           DISPLAY "FULL TRUE".
           PERFORM SHOW.
           INITIALIZE A N V E (1).
           MOVE "" TO G-D.
           SET A-ON N-ON V-ON G-ON E-ON (1) E-ON (2) TO FALSE.
           DISPLAY "EMPTY FALSE".
           PERFORM SHOW.
           SET A-ON N-ON V-ON G-ON E-ON (1) E-ON (2) TO TRUE.
           DISPLAY "EMPTY TRUE".
           PERFORM SHOW.
           STOP RUN.
       SHOW.
           DISPLAY "A[" A "] V[" V "] G[" G-D
               "] E[" E (1) "][" E (2) "]".
           EVALUATE FUNCTION LENGTH (N)
               WHEN 0 DISPLAY "N OF LENGTH ZERO"
               WHEN OTHER
                   IF N-ON
                       DISPLAY "N TRUE"
                   ELSE
                       DISPLAY "N FALSE"
                   END-IF
           END-EVALUATE.
