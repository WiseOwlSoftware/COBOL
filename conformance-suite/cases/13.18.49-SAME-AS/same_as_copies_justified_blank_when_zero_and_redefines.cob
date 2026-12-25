      *>--- conformance-case
      *> id: same_as_copies_justified_blank_when_zero_and_redefines
      *> rules: [2002-GR-13.16.47.3-1, 2014-GR-13.18.49.3-1,
      *>    GR-13.18.49.4-1, 2002-GR-13.16.47.3-2,
      *>    2014-GR-13.18.49.3-2, GR-13.18.49.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.4 GR1: the effect is "as though the data description
      *> identified by data-name-1 had been coded in place of the SAME AS
      *> clause", without some clauses "specified for data-name-1", REDEFINES
      *> among them. GR2 a): the subordinate elements "have the same names,
      *> descriptions, and hierarchy as the subordinate elements of
      *> data-name-1".
      *> C, a group: J is justified right, Z is blank when zero, and Q still
      *> redefines R, as only a REDEFINES clause of data-name-1 itself is
      *> left out: 5 + 3 + 4 positions, and Q has the digits of R. F and D
      *> are the same two clauses for an elementary data-name-1.
      *> Fails if only PICTURE, USAGE and VALUE are copied, or if Q gets
      *> storage of its own (four more positions).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMECLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  M.
           05  J PIC X(5) JUSTIFIED RIGHT.
           05  Z PIC ZZ9 BLANK WHEN ZERO.
           05  R PIC X(4).
           05  Q REDEFINES R PIC 9(4).
       01  C SAME AS M.
       01  E PIC X(5) JUSTIFIED RIGHT.
       01  F SAME AS E.
       01  B PIC 999 BLANK WHEN ZERO.
       01  D SAME AS B.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO J OF C
           MOVE 0 TO Z OF C
           MOVE "1234" TO R OF C
           DISPLAY "C=[" C "]"
           IF Q OF C = 1234
               DISPLAY "Q REDEFINES R"
           ELSE
               DISPLAY "Q ELSEWHERE"
           END-IF
           MOVE "AB" TO F
           DISPLAY "F=[" F "]"
           MOVE 0 TO D
           DISPLAY "D=[" D "]"
           STOP RUN.
