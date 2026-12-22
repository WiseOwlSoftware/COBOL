      *>--- conformance-case
      *> id: GR-14_6_7-p1
      *> rules: [GR-14.6.7-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.7 (GR-14.6.7-p1): "An operand is a sending
      *> operand if its contents prior to the execution of a
      *> statement may be ..."
      *> Each statement stores into an item that sizes one of its own
      *> operands: an operand treated otherwise than as a sending or
      *> a receiving operand changes its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5119SIBS-F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9.
       01  W   PIC X(6).
       01  S   PIC X(6).
       01  R.
           05  H  PIC X.
           05  G.
               10  E  PIC X OCCURS 1 TO 6 TIMES DEPENDING ON N.
       01  T.
           05  TE PIC X OCCURS 1 TO 6 TIMES DEPENDING ON N
                  INDEXED BY IX.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 6 TO N. MOVE "H......" TO R. MOVE 1 TO N.
           STRING "XYZ" DELIMITED SIZE INTO G WITH POINTER N
               ON OVERFLOW DISPLAY "L1 OVERFLOW"
           END-STRING.
           MOVE N TO N-E
           DISPLAY "L1 " N-E.
           MOVE 6 TO N. DISPLAY "L1 " R.
           MOVE "H2,XYZW" TO R. MOVE SPACES TO W.
           UNSTRING G DELIMITED "," INTO N W.
           MOVE N TO N-E
           DISPLAY "L2 " N-E " " W.
           MOVE 6 TO N. MOVE "H2ABCDE" TO R.
           MOVE G TO N W.
           MOVE N TO N-E
           DISPLAY "L3 " N-E " " W.
           MOVE 6 TO N. MOVE "H......" TO R. MOVE "000003" TO S.
           MOVE S TO N G.
           MOVE 6 TO N. DISPLAY "L4 " R.
           MOVE "ABCDEF" TO T. MOVE 2 TO N.
           SET IX TO 1.
           SEARCH TE VARYING N
               AT END
               MOVE N TO N-E
               DISPLAY "L5 END N " N-E
               WHEN TE (IX) = "E"
               MOVE N TO N-E
               DISPLAY "L5 FOUND N " N-E
           END-SEARCH.
           STOP RUN.
