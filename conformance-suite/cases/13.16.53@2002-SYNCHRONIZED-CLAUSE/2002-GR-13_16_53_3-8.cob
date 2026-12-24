      *>--- conformance-case
      *> id: 2002-GR-13_16_53_3-8
      *> rules: [GR-13.18.55.4-9, 2002-GR-13.16.53.3-8,
      *>    2014-GR-13.18.55.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:13.18.55.4 GR9b: the FILLER the implementor generates
      *> before a synchronized item is included in "The size of any
      *> group item to which the FILLER item belongs" and in "The
      *> number of bytes allocated when the group item of which the
      *> FILLER item is a part appears as the object of a REDEFINES
      *> clause". How much FILLER there is, if any, is the
      *> implementor's.
      *> The last character of GRP is C, so its size counts whatever
      *> stands before B. G is redefined by an item of one character;
      *> Z, the item after it, stands past all of G, and T is one
      *> character longer than G.
      *> §2014:13.18.55.3 GR8 and §2002:13.16.53.3 GR8 are the same.
      *> Fails if the size of the group leaves out the FILLER, or if
      *> the item after the redefinition overlays the end of the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  A    PIC X.
           05  B    PIC S9(9) USAGE BINARY SYNCHRONIZED.
           05  C    PIC X.
       01  T.
           05  G.
               10  A2 PIC X.
               10  B2 PIC S9(9) USAGE BINARY SYNCHRONIZED.
               10  C2 PIC X.
           05  GR REDEFINES G PIC X.
           05  Z PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "P" TO A.
           MOVE 12345 TO B.
           MOVE "Q" TO C.
           IF GRP (FUNCTION LENGTH (GRP):1) = "Q"
               DISPLAY "LAST OK"
           ELSE
               DISPLAY "LAST BAD"
           END-IF.
           IF GRP (1:1) = "P"
               DISPLAY "FIRST OK"
           ELSE
               DISPLAY "FIRST BAD"
           END-IF.
           MOVE "P" TO A2.
           MOVE 12345 TO B2.
           MOVE "Q" TO C2.
           MOVE "R" TO Z.
           IF C2 = "Q" AND A2 = "P" AND B2 = 12345
               DISPLAY "Z IS PAST THE GROUP"
           ELSE
               DISPLAY "Z IS IN THE GROUP"
           END-IF.
           IF T (FUNCTION LENGTH (T):1) = "R"
               DISPLAY "Z IS THE LAST CHARACTER"
           ELSE
               DISPLAY "Z IS NOT THE LAST CHARACTER"
           END-IF.
           IF FUNCTION LENGTH (T) = FUNCTION LENGTH (G) + 1
               DISPLAY "SIZE OK"
           ELSE
               DISPLAY "SIZE WRONG"
           END-IF.
           STOP RUN.
