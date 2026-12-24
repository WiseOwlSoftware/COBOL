      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-literal
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 GR5 leaves the outcome of a fatal
      *> condition whose checking is off to the implementor;
      *> D-FATAL-UNCHECKED (docs/conformance section 3) states it.
      *> EC-BOUND-SUBSCRIPT, a subscript out of range that is a
      *>   literal or an expression of literals, alone or beside a
      *>   subscript in range (kb/Work PB8251). The outcome is that of
      *>   a run-time value, in the two storage forms: no character, a
      *>   number 0, a bit item zeros, a digit of the number "0"; a
      *>   called program reads that value and its own stores, and
      *>   nothing in the record changes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A63LIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S9(4) VALUE 1.
       01 TX PIC X(2).
       01 TD PIC X(2).
       01 TB PIC 1(8).
       01 TG PIC X(4).
       01 R1.
          05 BEF PIC X(3) VALUE "xyz".
          05 A OCCURS 2.
             10 E OCCURS 3.
                15 X PIC X(2) VALUE "ab".
                15 D PIC 9(2) VALUE 12.
                15 C PIC S9(4) COMP VALUE 7.
                15 B PIC 1(8) VALUE B"01000001".
                15 G.
                   20 G1 PIC X(2) VALUE "gg".
                   20 G2 PIC S9(4) COMP VALUE 5.
          05 AFT PIC X(3) VALUE "uvw".
       01 R2.
          05 BEF PIC X(3) VALUE "xyz".
          05 A OCCURS 2.
             10 E OCCURS 3.
                15 X PIC X(2) VALUE "ab".
                15 D PIC 9(2) VALUE 12.
                15 C PIC S9(4) COMP VALUE 7.
                15 B PIC 1(8) VALUE B"01000001".
                15 G.
                   20 G1 PIC X(2) VALUE "gg".
                   20 G2 PIC S9(4) COMP VALUE 5.
          05 AFT PIC X(3) VALUE "uvw".
       01 R2-R REDEFINES R2 PIC X(4).
       01 KEPT-R1 PIC X(114).
       01 KEPT-R2 PIC X(114).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE R1 TO KEPT-R1. MOVE R2 TO KEPT-R2.
           DISPLAY "R1 (2, 4) [" X OF R1 (2, 4) "]["
              D OF R1 (2, 4) "][" C OF R1 (2, 4)
              "][" B OF R1 (2, 4) "]["
              D OF R1 (2, 4) (2:1) "]".
           MOVE ALL "*" TO TX TD TG. MOVE ALL B"1" TO TB.
           MOVE X OF R1 (2, 4) TO TX.
           MOVE D OF R1 (2, 4) TO TD.
           MOVE B OF R1 (2, 4) TO TB.
           MOVE G OF R1 (2, 4) TO TG.
           DISPLAY "   [" TX "][" TD "][" TB "][" TG "]".
           IF D OF R1 (2, 4) IS NUMERIC
              AND D OF R1 (2, 4) = 0
              AND C OF R1 (2, 4) = 0
              DISPLAY "   ZERO" END-IF.
           CALL "A63LITS" USING BY CONTENT X OF R1 (2, 4)
              D OF R1 (2, 4) C OF R1 (2, 4)
              B OF R1 (2, 4).
           CALL "A63LITS" USING BY REFERENCE X OF R1 (2, 4)
              D OF R1 (2, 4) C OF R1 (2, 4)
              B OF R1 (2, 4).
           MOVE "##" TO X OF R1 (2, 4).
           MOVE 9 TO D OF R1 (2, 4).
           ADD 1 TO C OF R1 (2, 4).
           MOVE B"11111111" TO B OF R1 (2, 4).
           MOVE "####" TO G OF R1 (2, 4).
           IF R1 NOT = KEPT-R1 DISPLAY "   CHANGED" END-IF.
           DISPLAY "R2 (2, 4) [" X OF R2 (2, 4) "]["
              D OF R2 (2, 4) "][" C OF R2 (2, 4)
              "][" B OF R2 (2, 4) "]["
              D OF R2 (2, 4) (2:1) "]".
           MOVE ALL "*" TO TX TD TG. MOVE ALL B"1" TO TB.
           MOVE X OF R2 (2, 4) TO TX.
           MOVE D OF R2 (2, 4) TO TD.
           MOVE B OF R2 (2, 4) TO TB.
           MOVE G OF R2 (2, 4) TO TG.
           DISPLAY "   [" TX "][" TD "][" TB "][" TG "]".
           IF D OF R2 (2, 4) IS NUMERIC
              AND D OF R2 (2, 4) = 0
              AND C OF R2 (2, 4) = 0
              DISPLAY "   ZERO" END-IF.
           CALL "A63LITS" USING BY CONTENT X OF R2 (2, 4)
              D OF R2 (2, 4) C OF R2 (2, 4)
              B OF R2 (2, 4).
           CALL "A63LITS" USING BY REFERENCE X OF R2 (2, 4)
              D OF R2 (2, 4) C OF R2 (2, 4)
              B OF R2 (2, 4).
           MOVE "##" TO X OF R2 (2, 4).
           MOVE 9 TO D OF R2 (2, 4).
           ADD 1 TO C OF R2 (2, 4).
           MOVE B"11111111" TO B OF R2 (2, 4).
           MOVE "####" TO G OF R2 (2, 4).
           IF R2 NOT = KEPT-R2 DISPLAY "   CHANGED" END-IF.
           DISPLAY "R1 (0, 2) [" X OF R1 (0, 2) "]["
              D OF R1 (0, 2) "][" C OF R1 (0, 2)
              "][" B OF R1 (0, 2) "]["
              D OF R1 (0, 2) (2:1) "]".
           MOVE ALL "*" TO TX TD TG. MOVE ALL B"1" TO TB.
           MOVE X OF R1 (0, 2) TO TX.
           MOVE D OF R1 (0, 2) TO TD.
           MOVE B OF R1 (0, 2) TO TB.
           MOVE G OF R1 (0, 2) TO TG.
           DISPLAY "   [" TX "][" TD "][" TB "][" TG "]".
           IF D OF R1 (0, 2) IS NUMERIC
              AND D OF R1 (0, 2) = 0
              AND C OF R1 (0, 2) = 0
              DISPLAY "   ZERO" END-IF.
           CALL "A63LITS" USING BY CONTENT X OF R1 (0, 2)
              D OF R1 (0, 2) C OF R1 (0, 2)
              B OF R1 (0, 2).
           CALL "A63LITS" USING BY REFERENCE X OF R1 (0, 2)
              D OF R1 (0, 2) C OF R1 (0, 2)
              B OF R1 (0, 2).
           MOVE "##" TO X OF R1 (0, 2).
           MOVE 9 TO D OF R1 (0, 2).
           ADD 1 TO C OF R1 (0, 2).
           MOVE B"11111111" TO B OF R1 (0, 2).
           MOVE "####" TO G OF R1 (0, 2).
           IF R1 NOT = KEPT-R1 DISPLAY "   CHANGED" END-IF.
           DISPLAY "R2 (0, 2) [" X OF R2 (0, 2) "]["
              D OF R2 (0, 2) "][" C OF R2 (0, 2)
              "][" B OF R2 (0, 2) "]["
              D OF R2 (0, 2) (2:1) "]".
           MOVE ALL "*" TO TX TD TG. MOVE ALL B"1" TO TB.
           MOVE X OF R2 (0, 2) TO TX.
           MOVE D OF R2 (0, 2) TO TD.
           MOVE B OF R2 (0, 2) TO TB.
           MOVE G OF R2 (0, 2) TO TG.
           DISPLAY "   [" TX "][" TD "][" TB "][" TG "]".
           IF D OF R2 (0, 2) IS NUMERIC
              AND D OF R2 (0, 2) = 0
              AND C OF R2 (0, 2) = 0
              DISPLAY "   ZERO" END-IF.
           CALL "A63LITS" USING BY CONTENT X OF R2 (0, 2)
              D OF R2 (0, 2) C OF R2 (0, 2)
              B OF R2 (0, 2).
           CALL "A63LITS" USING BY REFERENCE X OF R2 (0, 2)
              D OF R2 (0, 2) C OF R2 (0, 2)
              B OF R2 (0, 2).
           MOVE "##" TO X OF R2 (0, 2).
           MOVE 9 TO D OF R2 (0, 2).
           ADD 1 TO C OF R2 (0, 2).
           MOVE B"11111111" TO B OF R2 (0, 2).
           MOVE "####" TO G OF R2 (0, 2).
           IF R2 NOT = KEPT-R2 DISPLAY "   CHANGED" END-IF.
           DISPLAY "R1 (I, 4) [" X OF R1 (I, 4) "]["
              D OF R1 (I, 4) "][" C OF R1 (I, 4)
              "][" B OF R1 (I, 4) "]["
              D OF R1 (I, 4) (2:1) "]".
           MOVE ALL "*" TO TX TD TG. MOVE ALL B"1" TO TB.
           MOVE X OF R1 (I, 4) TO TX.
           MOVE D OF R1 (I, 4) TO TD.
           MOVE B OF R1 (I, 4) TO TB.
           MOVE G OF R1 (I, 4) TO TG.
           DISPLAY "   [" TX "][" TD "][" TB "][" TG "]".
           IF D OF R1 (I, 4) IS NUMERIC
              AND D OF R1 (I, 4) = 0
              AND C OF R1 (I, 4) = 0
              DISPLAY "   ZERO" END-IF.
           CALL "A63LITS" USING BY CONTENT X OF R1 (I, 4)
              D OF R1 (I, 4) C OF R1 (I, 4)
              B OF R1 (I, 4).
           CALL "A63LITS" USING BY REFERENCE X OF R1 (I, 4)
              D OF R1 (I, 4) C OF R1 (I, 4)
              B OF R1 (I, 4).
           MOVE "##" TO X OF R1 (I, 4).
           MOVE 9 TO D OF R1 (I, 4).
           ADD 1 TO C OF R1 (I, 4).
           MOVE B"11111111" TO B OF R1 (I, 4).
           MOVE "####" TO G OF R1 (I, 4).
           IF R1 NOT = KEPT-R1 DISPLAY "   CHANGED" END-IF.
           DISPLAY "R2 (I, 4) [" X OF R2 (I, 4) "]["
              D OF R2 (I, 4) "][" C OF R2 (I, 4)
              "][" B OF R2 (I, 4) "]["
              D OF R2 (I, 4) (2:1) "]".
           MOVE ALL "*" TO TX TD TG. MOVE ALL B"1" TO TB.
           MOVE X OF R2 (I, 4) TO TX.
           MOVE D OF R2 (I, 4) TO TD.
           MOVE B OF R2 (I, 4) TO TB.
           MOVE G OF R2 (I, 4) TO TG.
           DISPLAY "   [" TX "][" TD "][" TB "][" TG "]".
           IF D OF R2 (I, 4) IS NUMERIC
              AND D OF R2 (I, 4) = 0
              AND C OF R2 (I, 4) = 0
              DISPLAY "   ZERO" END-IF.
           CALL "A63LITS" USING BY CONTENT X OF R2 (I, 4)
              D OF R2 (I, 4) C OF R2 (I, 4)
              B OF R2 (I, 4).
           CALL "A63LITS" USING BY REFERENCE X OF R2 (I, 4)
              D OF R2 (I, 4) C OF R2 (I, 4)
              B OF R2 (I, 4).
           MOVE "##" TO X OF R2 (I, 4).
           MOVE 9 TO D OF R2 (I, 4).
           ADD 1 TO C OF R2 (I, 4).
           MOVE B"11111111" TO B OF R2 (I, 4).
           MOVE "####" TO G OF R2 (I, 4).
           IF R2 NOT = KEPT-R2 DISPLAY "   CHANGED" END-IF.
           DISPLAY "R1 (3, I) [" X OF R1 (3, I) "]["
              D OF R1 (3, I) "][" C OF R1 (3, I)
              "][" B OF R1 (3, I) "]["
              D OF R1 (3, I) (2:1) "]".
           MOVE ALL "*" TO TX TD TG. MOVE ALL B"1" TO TB.
           MOVE X OF R1 (3, I) TO TX.
           MOVE D OF R1 (3, I) TO TD.
           MOVE B OF R1 (3, I) TO TB.
           MOVE G OF R1 (3, I) TO TG.
           DISPLAY "   [" TX "][" TD "][" TB "][" TG "]".
           IF D OF R1 (3, I) IS NUMERIC
              AND D OF R1 (3, I) = 0
              AND C OF R1 (3, I) = 0
              DISPLAY "   ZERO" END-IF.
           CALL "A63LITS" USING BY CONTENT X OF R1 (3, I)
              D OF R1 (3, I) C OF R1 (3, I)
              B OF R1 (3, I).
           CALL "A63LITS" USING BY REFERENCE X OF R1 (3, I)
              D OF R1 (3, I) C OF R1 (3, I)
              B OF R1 (3, I).
           MOVE "##" TO X OF R1 (3, I).
           MOVE 9 TO D OF R1 (3, I).
           ADD 1 TO C OF R1 (3, I).
           MOVE B"11111111" TO B OF R1 (3, I).
           MOVE "####" TO G OF R1 (3, I).
           IF R1 NOT = KEPT-R1 DISPLAY "   CHANGED" END-IF.
           DISPLAY "R2 (3, I) [" X OF R2 (3, I) "]["
              D OF R2 (3, I) "][" C OF R2 (3, I)
              "][" B OF R2 (3, I) "]["
              D OF R2 (3, I) (2:1) "]".
           MOVE ALL "*" TO TX TD TG. MOVE ALL B"1" TO TB.
           MOVE X OF R2 (3, I) TO TX.
           MOVE D OF R2 (3, I) TO TD.
           MOVE B OF R2 (3, I) TO TB.
           MOVE G OF R2 (3, I) TO TG.
           DISPLAY "   [" TX "][" TD "][" TB "][" TG "]".
           IF D OF R2 (3, I) IS NUMERIC
              AND D OF R2 (3, I) = 0
              AND C OF R2 (3, I) = 0
              DISPLAY "   ZERO" END-IF.
           CALL "A63LITS" USING BY CONTENT X OF R2 (3, I)
              D OF R2 (3, I) C OF R2 (3, I)
              B OF R2 (3, I).
           CALL "A63LITS" USING BY REFERENCE X OF R2 (3, I)
              D OF R2 (3, I) C OF R2 (3, I)
              B OF R2 (3, I).
           MOVE "##" TO X OF R2 (3, I).
           MOVE 9 TO D OF R2 (3, I).
           ADD 1 TO C OF R2 (3, I).
           MOVE B"11111111" TO B OF R2 (3, I).
           MOVE "####" TO G OF R2 (3, I).
           IF R2 NOT = KEPT-R2 DISPLAY "   CHANGED" END-IF.
           DISPLAY "R1 (2, 1 + 3) [" X OF R1 (2, 1 + 3) "]["
              D OF R1 (2, 1 + 3) "][" C OF R1 (2, 1 + 3)
              "][" B OF R1 (2, 1 + 3) "]["
              D OF R1 (2, 1 + 3) (2:1) "]".
           MOVE ALL "*" TO TX TD TG. MOVE ALL B"1" TO TB.
           MOVE X OF R1 (2, 1 + 3) TO TX.
           MOVE D OF R1 (2, 1 + 3) TO TD.
           MOVE B OF R1 (2, 1 + 3) TO TB.
           MOVE G OF R1 (2, 1 + 3) TO TG.
           DISPLAY "   [" TX "][" TD "][" TB "][" TG "]".
           IF D OF R1 (2, 1 + 3) IS NUMERIC
              AND D OF R1 (2, 1 + 3) = 0
              AND C OF R1 (2, 1 + 3) = 0
              DISPLAY "   ZERO" END-IF.
           CALL "A63LITS" USING BY CONTENT X OF R1 (2, 1 + 3)
              D OF R1 (2, 1 + 3) C OF R1 (2, 1 + 3)
              B OF R1 (2, 1 + 3).
           CALL "A63LITS" USING BY REFERENCE X OF R1 (2, 1 + 3)
              D OF R1 (2, 1 + 3) C OF R1 (2, 1 + 3)
              B OF R1 (2, 1 + 3).
           MOVE "##" TO X OF R1 (2, 1 + 3).
           MOVE 9 TO D OF R1 (2, 1 + 3).
           ADD 1 TO C OF R1 (2, 1 + 3).
           MOVE B"11111111" TO B OF R1 (2, 1 + 3).
           MOVE "####" TO G OF R1 (2, 1 + 3).
           IF R1 NOT = KEPT-R1 DISPLAY "   CHANGED" END-IF.
           DISPLAY "R2 (2, 1 + 3) [" X OF R2 (2, 1 + 3) "]["
              D OF R2 (2, 1 + 3) "][" C OF R2 (2, 1 + 3)
              "][" B OF R2 (2, 1 + 3) "]["
              D OF R2 (2, 1 + 3) (2:1) "]".
           MOVE ALL "*" TO TX TD TG. MOVE ALL B"1" TO TB.
           MOVE X OF R2 (2, 1 + 3) TO TX.
           MOVE D OF R2 (2, 1 + 3) TO TD.
           MOVE B OF R2 (2, 1 + 3) TO TB.
           MOVE G OF R2 (2, 1 + 3) TO TG.
           DISPLAY "   [" TX "][" TD "][" TB "][" TG "]".
           IF D OF R2 (2, 1 + 3) IS NUMERIC
              AND D OF R2 (2, 1 + 3) = 0
              AND C OF R2 (2, 1 + 3) = 0
              DISPLAY "   ZERO" END-IF.
           CALL "A63LITS" USING BY CONTENT X OF R2 (2, 1 + 3)
              D OF R2 (2, 1 + 3) C OF R2 (2, 1 + 3)
              B OF R2 (2, 1 + 3).
           CALL "A63LITS" USING BY REFERENCE X OF R2 (2, 1 + 3)
              D OF R2 (2, 1 + 3) C OF R2 (2, 1 + 3)
              B OF R2 (2, 1 + 3).
           MOVE "##" TO X OF R2 (2, 1 + 3).
           MOVE 9 TO D OF R2 (2, 1 + 3).
           ADD 1 TO C OF R2 (2, 1 + 3).
           MOVE B"11111111" TO B OF R2 (2, 1 + 3).
           MOVE "####" TO G OF R2 (2, 1 + 3).
           IF R2 NOT = KEPT-R2 DISPLAY "   CHANGED" END-IF.
           STOP RUN.
       END PROGRAM A63LIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A63LITS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(2).
       01 D PIC 9(2).
       01 C PIC S9(4) COMP.
       01 B PIC 1(8).
       PROCEDURE DIVISION USING X D C B.
       MAIN-P.
           DISPLAY "   IN [" X "][" D "][" C "][" B "]"
              WITH NO ADVANCING.
           MOVE "zz" TO X. MOVE 9 TO D. MOVE 8 TO C.
           MOVE B"11110000" TO B.
           DISPLAY " THEN [" X "][" D "][" C "][" B "]".
           GOBACK.
       END PROGRAM A63LITS.
