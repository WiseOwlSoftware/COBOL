      *>--- conformance-case
      *> id: suite14_odo_ends_the_record
      *> rules: [SR-13.18.38.3-22, 2014-SR-13.18.38.2-22,
      *>    2002-SR-13.16.36.2-20, 1985-SR-VI.5.8.3-10,
      *>    2002-SR-8.4.1.2.2-2, 2014-SR-8.4.1.2.2-2, SR-8.4.2.3.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:13.18.38.2 SR22: "The subject of the entry may be
      *> followed within that record description only by data
      *> description entries that are subordinate to it."
      *> The legal side: the table T is the last entry of its record at
      *> its own level, and three entries follow it, all subordinate to
      *> it at two levels. The entries before it (N, H) are not
      *> restricted. The next record begins with a new level 01.
      *> With N = 2 the group is one digit, two characters and two
      *> occurrences of three characters; with N = 3 a third occurrence
      *> follows, stored again after N has grown (its content was
      *> undefined while N was 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ODOEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  N PIC 9 VALUE 3.
           05  H PIC X(2) VALUE "HD".
           05  T OCCURS 1 TO 3 TIMES DEPENDING ON N.
               10  A PIC X.
               10  B.
                   15  C PIC X.
                   15  D PIC X.
       01  S PIC X(14) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "X" TO A (1).
           MOVE "P" TO C (1).
           MOVE "1" TO D (1).
           MOVE "Y" TO A (2).
           MOVE "Q" TO C (2).
           MOVE "2" TO D (2).
           MOVE "Z" TO A (3).
           MOVE "R" TO C (3).
           MOVE "3" TO D (3).
           MOVE 2 TO N.
           MOVE R TO S.
           DISPLAY "[" S "]".
           MOVE 3 TO N.
           MOVE "Z" TO A (3).
           MOVE "R" TO C (3).
           MOVE "4" TO D (3).
           MOVE R TO S.
           DISPLAY "[" S "]".
           STOP RUN.
