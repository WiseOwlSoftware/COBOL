      *>--- conformance-case
      *> id: pb7249-validate-destination-identified-at-store
      *> rules: [GR-13.18.18.4-1, GR-13.18.18.4-5, GR-13.18.18.4-6, GR-14.9.25.4-1,
      *>    2014-GR-13.18.18.3-6, 2014-GR-13.18.18.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.18.4 GR1 and GR6: each DESTINATION clause is an
      *> implicit MOVE, "according to the rules for the MOVE statement",
      *> and §2023:14.9.25.4 GR1: "Item identification for identifier-2
      *> is performed immediately before the data is moved to the
      *> respective data item". Each subscript here divides, so it
      *> is computed into a temporary; that temporary is computed at
      *> each store, never once ahead of the statement.
      *>   - REC: A's DESTINATION moves 2 to IX first; B's receiver
      *>     OUT-T(IX / 1) is identified after that store, so it is
      *>     OUT-T(2) and takes 7; C's receiver OUT-T(IX) is OUT-T(2)
      *>     too and takes 5: OUT-T is 0, 5, 0 and IX is 2.
      *>   - REC2: K is 1, 2, 3 (GR5: the VARYING subscript stores
      *>     each occurrence in its own destination occurrence). E is
      *>     "x", "2", "x"; an invalid E takes its default DEF-T(K / 1):
      *>     OUT2-T is 7, 2, 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IX         PIC 9 VALUE 1.
       01  DEFS       VALUE "789".
           05  DEF-T  PIC 9 OCCURS 3.
       01  OUT-G.
           05  OUT-T  PIC 9 OCCURS 3.
       01  OUT2-G.
           05  OUT2-T PIC 9 OCCURS 3.
       01  REC.
           05  A      PIC 9 DESTINATION IX.
           05  B      PIC 9 DESTINATION OUT-T(IX / 1).
           05  C      PIC 9 DESTINATION OUT-T(IX).
       01  REC2.
           05  T      OCCURS 3 VARYING K.
               10  E  PIC 9 DEFAULT DEF-T(K / 1)
                      DESTINATION OUT2-T(K / 1).
       01  IX-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "275" TO REC
           MOVE ALL "0" TO OUT-G
           VALIDATE REC
           MOVE IX TO IX-E
           DISPLAY "1 OUT-T=[" OUT-G "] IX=" IX-E
           MOVE "x2x" TO REC2
           MOVE ALL "0" TO OUT2-G
           VALIDATE REC2
           DISPLAY "2 OUT2-T=[" OUT2-G "]"
           STOP RUN.
