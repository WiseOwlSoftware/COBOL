      *>--- conformance-case
      *> id: pb7248-corresponding-odo-group-current-length
      *> rules: [GR-14.7.6-2, GR-14.7.6-4, GR-13.18.38.4-8,
      *>    2014-GR-14.7.5-2]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.7.6 rule 4 excludes a data item that "contains an
      *> OCCURS, REDEFINES, or RENAMES clause": V of A, a group whose own
      *> entry has none, corresponds to the elementary V of B (rule 2).
      *> §2023:13.18.38.4 GR8 a: a group holding an occurs-depending
      *> table whose data-name-1 is outside the group is used at the
      *> length the value of data-name-1 gives, as a sender and as a
      *> receiver.
      *> Expected, with N = 3 (V of A is 3 characters):
      *>  1 MOVE CORRESPONDING A TO B: V of B takes "ABC" padded with
      *>    spaces: "ABC   ".
      *>  2 MOVE CORRESPONDING B TO A: V of A takes the first 3
      *>    characters of "XYZQRS": A is "XYZ" read at N = 3 (the
      *>    content of the occurrences above N is undefined, GR7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7248C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N          PIC 9.
       01  A.
           05  V.
               10  V-E  PIC X OCCURS 1 TO 6 DEPENDING ON N.
       01  B.
           05  V      PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 6 TO N
           MOVE "ABCDEF" TO A
           MOVE 3 TO N
           MOVE "******" TO B
           MOVE CORRESPONDING A TO B
           DISPLAY "1 [" V OF B "]"
           MOVE "XYZQRS" TO B
           MOVE CORRESPONDING B TO A
           DISPLAY "2 [" A "]"
           STOP RUN.
