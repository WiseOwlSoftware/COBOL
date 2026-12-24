      *>--- conformance-case
      *> id: GR-14_6_7-p1
      *> rules: [GR-14.6.7-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.7: "An operand is a sending operand if its contents
      *> prior to the execution of a statement may be used by the
      *> execution of the statement. An operand is a receiving operand
      *> if its contents may be changed by the execution of the
      *> statement ... For some statements, an operand is both a
      *> sending operand and a receiving operand." NUM holds XY before
      *> each of the statements A to H. Checking for
      *> EC-DATA-INCOMPATIBLE shows which of them use that content:
      *> 14.6.13.2 raises the condition for a sending operand only, and
      *> "The content of a data item is not referenced when the data
      *> item is a receiving operand, unless that data item is also a
      *> sending data item." NUM is a receiving operand in A to D (the
      *> target of MOVE and COMPUTE, of INITIALIZE, the COUNT item of
      *> UNSTRING), a sending operand in E, and both in F to H (the sum
      *> of ADD, the TALLYING item of INSPECT, the pointer of STRING).
      *> In I to K the statement changes N, which gives the length of
      *> its group G (13.18.38.4 8) a): the value at the start of the
      *> operation counts). I: G has one character, so Y overflows and
      *> N is 2. J and K: G is sent with its six characters although N
      *> becomes 2.
      *> Fails if an operand is taken for another kind: a line A to D
      *> then prints EC-DATA-INCOMPATIBLE, or one of E to H does not.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPKINDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NX       PIC X(2).
       01  NUM      REDEFINES NX PIC 99.
       01  OUT-N    PIC 99.
       01  SRC      PIC X(4) VALUE "AAB,".
       01  AREA-1   PIC X(4).
       01  N        PIC 9.
       01  N-X      PIC X.
       01  W        PIC X(6).
       01  R.
           05  H    PIC X.
           05  G.
               10  E PIC X OCCURS 1 TO 6 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       D1-P.
           DISPLAY "  EC-DATA-INCOMPATIBLE"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "XY" TO NX
           DISPLAY "A MOVE TO"
           MOVE 5 TO NUM
           DISPLAY "  " NX
           MOVE "XY" TO NX
           DISPLAY "B COMPUTE"
           COMPUTE NUM = 4 + 3
           DISPLAY "  " NX
           MOVE "XY" TO NX
           DISPLAY "C INITIALIZE"
           INITIALIZE NUM
           DISPLAY "  " NX
           MOVE "XY" TO NX
           DISPLAY "D UNSTRING COUNT"
           UNSTRING SRC DELIMITED BY "," INTO W COUNT IN NUM
           DISPLAY "  " NX
           MOVE "XY" TO NX
           DISPLAY "E MOVE FROM"
           MOVE NUM TO OUT-N
           DISPLAY "F ADD TO"
           ADD 1 TO NUM
           MOVE "XY" TO NX
           DISPLAY "G INSPECT TALLYING"
           INSPECT SRC TALLYING NUM FOR ALL "A"
           MOVE "XY" TO NX
           DISPLAY "H STRING POINTER"
           STRING "Q" DELIMITED BY SIZE INTO AREA-1
               WITH POINTER NUM
           MOVE 6 TO N
           MOVE "H......" TO R
           MOVE 1 TO N
           STRING "XYZ" DELIMITED BY SIZE INTO G WITH POINTER N
               ON OVERFLOW DISPLAY "I OVERFLOW"
           END-STRING
           MOVE N TO N-X
           DISPLAY "I " N-X " " E (1)
           MOVE 6 TO N
           MOVE "H2,XYZW" TO R
           MOVE SPACES TO W
           UNSTRING G DELIMITED BY "," INTO N W
           MOVE N TO N-X
           DISPLAY "J " N-X " [" W "]"
           MOVE 6 TO N
           MOVE "H2ABCDE" TO R
           MOVE G TO N W
           MOVE N TO N-X
           DISPLAY "K " N-X " [" W "]"
           STOP RUN.
