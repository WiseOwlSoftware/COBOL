      *>--- conformance-case
      *> id: pb190_reverse_argument_shapes_2002
      *> rules: [RV-15.78.4-1]
      *> accept: [2002]
      *> requires: [2002-B.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: its FUNCTION REVERSE arguments SPACE and ALL
      *>   "AB" are not alphanumeric literals, which §2002:15.2 AR2
      *>   requires of the argument.
      *> kb/Work PB190 - FUNCTION REVERSE, §2002:15.65.3 RV1: "If argument-1 is a character string of length n, the
      *> returned value is a character string of length n such that for 1 ≤ j ≤ n, the character in position j
      *> of the returned value is the character from position n - j + 1 of argument-1."
      *>
      *> Three legal argument-1 shapes:
      *>   FIG - a FIGURATIVE CONSTANT. §2002:8.3.1.2.5.3 GR2c: "When a figurative constant is other than ALL
      *>         literal-1, the length of the string is one character", so n = 1 and RV1's returned value is that
      *>         same single space; into PIC X(10) it pads to ten spaces.
      *>   ALL - an ALL literal. §2002:8.3.1.2.5.3 GR2d: "The length of the string is the length of literal-1", so
      *>         n = 2 and the returned value is "BA" - position 1 takes position 2, position 2 takes position 1.
      *>   GRP - an alphanumeric GROUP containing a BINARY leaf. An alphanumeric group is of category alphanumeric, so its whole
      *>         image is a legal argument-1 whatever its leaves are. The size of `S9(4) BINARY` is the
      *>         implementor's (§2002:13.16.58.3 GR4), so the fixture pins neither bytes nor length: n is
      *>         FUNCTION LENGTH (G2), the reversed image lands in W-REV, a group of the same description and so of
      *>         the same length, and the fixture asserts RV1 itself, POSITION BY POSITION: reversed(j) =
      *>         image(n - j + 1) for every j from 1 to n.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB190REVSHAPES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G2.
          05 G2-A PIC X(3) VALUE "ABC".
          05 G2-N PIC S9(4) BINARY VALUE 4660.
       01 W-REV.
          05 W-REV-A PIC X(3).
          05 W-REV-N PIC S9(4) BINARY.
       01 W-X   PIC X(10).
       01 W-N   PIC 9(4).
       01 W-J   PIC 9(4).
       01 W-OK  PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION REVERSE(SPACE) TO W-X
           DISPLAY "FIG=[" W-X "]"
           MOVE FUNCTION REVERSE(ALL "AB") TO W-X
           DISPLAY "ALL=[" W-X "]"
           MOVE FUNCTION REVERSE(G2) TO W-REV
           MOVE FUNCTION LENGTH(G2) TO W-N
           MOVE "Y" TO W-OK
           PERFORM VARYING W-J FROM 1 BY 1 UNTIL W-J > W-N
              IF W-REV(W-J:1) NOT = G2(W-N - W-J + 1:1)
                 MOVE "N" TO W-OK
              END-IF
           END-PERFORM
           IF W-OK = "Y"
              DISPLAY "GRP=R1-HOLDS"
           ELSE
              DISPLAY "GRP=R1-FAILS"
           END-IF
           STOP RUN.
