      *>--- conformance-case
      *> id: suite02_destination_subscripts
      *> rules: [GR-13.18.18.4-5, 2014-GR-13.18.18.3-5,
      *>    2002-GR-13.16.17.3-5, GR-13.18.18.4-6,
      *>    2014-GR-13.18.18.3-6, 2002-GR-13.16.17.3-6,
      *>    2014-FMT-13.16.1, SR-13.18.18.3-1, 2002-SR-13.16.17.2-1,
      *>    2014-SR-13.18.18.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.18.4 GR5: "If a VARYING clause is not used,
      *> any subscripts specified in the DESTINATION clause are
      *> unchanged." E has three occurrences, 1, 2 and 3, and each
      *> one goes to the second element of OUT-1, which keeps the
      *> last one: 030. A compiler that steps the subscript gives
      *> 123 or stops at a bound.
      *> GR6: the data is moved to each identifier-1 "in the order
      *> specified". A holds 3 and IX holds 1: IX gets 3 first, and
      *> OUT-2 (IX) is then the third element: 003. A compiler that
      *> finds the element before it moves to IX gives 300.
      *> §2002:13.16.17.2 SR1, §2014:13.18.18.2 SR1: the MOVE has "the
      *> subject of the entry, qualified and subscripted where
      *> necessary", as its sending operand: E, a table element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02DSB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  E PIC 9 OCCURS 3 DESTINATION OUT-1 (2).
       01  R2.
           05  A PIC 9 DESTINATION IX OUT-2 (IX).
       01  IX PIC 9 VALUE 1.
       01  G-1.
           05  OUT-1 PIC 9 OCCURS 3.
       01  G-2.
           05  OUT-2 PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "000" TO G-1 G-2
           MOVE "123" TO R1
           VALIDATE R1
           DISPLAY G-1
           MOVE "3" TO R2
           VALIDATE R2
           DISPLAY G-2
           STOP RUN.
