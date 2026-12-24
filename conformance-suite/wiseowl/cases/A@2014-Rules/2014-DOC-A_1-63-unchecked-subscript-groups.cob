      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-subscript-groups
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 GR5 leaves the outcome of a fatal
      *> condition whose checking is off to the implementor;
      *> D-FATAL-UNCHECKED (docs/conformance section 3) states it.
      *> EC-BOUND-SUBSCRIPT, an occurrence that is or holds a bit
      *>   group or a national group, and one of a strong type with a
      *>   pointer (kb/Work PB8251). ALONE and S1 stand by
      *>   themselves; AGAIN is redefined, and the address of S2 is
      *>   taken, so both are held as their characters.
      *> A bit group is zeros and a national group spaces where its
      *>   content counts, and neither has a character to display.
      *>   The pointer is NULL. A group move of such an occurrence
      *>   gives each item its empty value, spaces, 0, zeros and NULL,
      *>   and a store into one is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A63GRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC S9(4).
       01 WB PIC 1(8).
       01 WN PIC N(3).
       01 ALONE.
          05 E OCCURS 2.
             10 GB GROUP-USAGE BIT.
                15 B1 PIC 1(3) VALUE B"101".
                15 B2 PIC 1(5) VALUE B"11111".
             10 GN GROUP-USAGE NATIONAL.
                15 N1 PIC N(2) VALUE N"mn".
                15 N2 PIC N(1) VALUE N"o".
       01 AGAIN.
          05 E OCCURS 2.
             10 GB GROUP-USAGE BIT.
                15 B1 PIC 1(3) VALUE B"101".
                15 B2 PIC 1(5) VALUE B"11111".
             10 GN GROUP-USAGE NATIONAL.
                15 N1 PIC N(2) VALUE N"mn".
                15 N2 PIC N(1) VALUE N"o".
       01 AGAIN-R REDEFINES AGAIN PIC X(4).
       01 KEPT PIC X(14).
       01 ST TYPEDEF STRONG.
          05 T OCCURS 2.
             10 P USAGE POINTER.
             10 Q PIC X(2).
             10 D PIC 9(3).
             10 N PIC N(2).
             10 B PIC 1(4) USAGE BIT.
             10 R PIC X(2) OCCURS 2.
       01 S0 TYPE ST.
       01 S1 TYPE ST.
       01 S2 TYPE ST.
       01 RT TYPEDEF USAGE POINTER TO ST.
       01 RP TYPE RT.
       01 WK PIC X.
       01 PW USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALONE TO KEPT.
           SET PW TO ADDRESS OF WK.
           SET RP TO ADDRESS OF S2.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
              SET P OF S0 (I) TO PW
              MOVE "qq" TO Q OF S0 (I)
              MOVE 123 TO D OF S0 (I)
              MOVE N"nn" TO N OF S0 (I)
              MOVE B"1010" TO B OF S0 (I)
              MOVE "rr" TO R OF S0 (I 1) R OF S0 (I 2)
           END-PERFORM.
           MOVE S0 TO S1. MOVE S0 TO S2.
           PERFORM SHOW VARYING I FROM -1 BY 1 UNTIL I > 4.
           STOP RUN.
       SHOW.
           IF I > 0 AND I < 3 EXIT PARAGRAPH END-IF.
           DISPLAY I.
           DISPLAY "ALONE [" GB OF ALONE (I) "][" GN OF ALONE (I) "]".
           MOVE GB OF ALONE (I) TO WB. MOVE GN OF ALONE (I) TO WN.
           DISPLAY "ALONE [" WB "][" WN "]".
           IF GB OF ALONE (I) = B"00000000" AND GN OF ALONE (I) = SPACES
              DISPLAY "ALONE EMPTY" END-IF.
           MOVE B"11001100" TO GB OF ALONE (I).
           MOVE N"zzz" TO GN OF ALONE (I).
           IF ALONE NOT = KEPT DISPLAY "CHANGED" MOVE KEPT TO ALONE
           END-IF.
           DISPLAY "AGAIN [" GB OF AGAIN (I) "][" GN OF AGAIN (I) "]".
           MOVE GB OF AGAIN (I) TO WB. MOVE GN OF AGAIN (I) TO WN.
           DISPLAY "AGAIN [" WB "][" WN "]".
           IF GB OF AGAIN (I) = B"00000000" AND GN OF AGAIN (I) = SPACES
              DISPLAY "AGAIN EMPTY" END-IF.
           MOVE B"11001100" TO GB OF AGAIN (I).
           MOVE N"zzz" TO GN OF AGAIN (I).
           IF AGAIN NOT = KEPT DISPLAY "CHANGED" MOVE KEPT TO AGAIN
           END-IF.
           MOVE T OF S1 (I) TO T OF S1 (1).
           IF P OF S1 (1) = NULL DISPLAY "S1 TO S1 NULL ["
              Q OF S1 (1) "][" D OF S1 (1) "][" N OF S1 (1) "]["
              B OF S1 (1) "][" R OF S1 (1 1) R OF S1 (1 2) "]"
           END-IF.
           MOVE T OF S0 (2) TO T OF S1 (1).
           MOVE T OF S1 (I) TO T OF S2 (1).
           IF P OF S2 (1) = NULL DISPLAY "S1 TO S2 NULL ["
              Q OF S2 (1) "][" D OF S2 (1) "][" N OF S2 (1) "]["
              B OF S2 (1) "][" R OF S2 (1 1) R OF S2 (1 2) "]"
           END-IF.
           MOVE T OF S0 (2) TO T OF S2 (1).
           MOVE T OF S2 (I) TO T OF S1 (1).
           IF P OF S1 (1) = NULL DISPLAY "S2 TO S1 NULL ["
              Q OF S1 (1) "][" D OF S1 (1) "][" N OF S1 (1) "]["
              B OF S1 (1) "][" R OF S1 (1 1) R OF S1 (1 2) "]"
           END-IF.
           MOVE T OF S0 (2) TO T OF S1 (1).
           MOVE T OF S2 (I) TO T OF S2 (1).
           IF P OF S2 (1) = NULL DISPLAY "S2 TO S2 NULL ["
              Q OF S2 (1) "][" D OF S2 (1) "][" N OF S2 (1) "]["
              B OF S2 (1) "][" R OF S2 (1 1) R OF S2 (1 2) "]"
           END-IF.
           MOVE T OF S0 (2) TO T OF S2 (1).
           IF P OF S1 (I) NOT = NULL DISPLAY "NOT NULL" END-IF.
           SET P OF S1 (I) TO ADDRESS OF WK.
           MOVE T OF S0 (1) TO T OF S1 (I).
           IF P OF S1 (1) NOT = PW OR P OF S1 (2) NOT = PW
              OR Q OF S1 (1) NOT = "qq" OR Q OF S1 (2) NOT = "qq"
              DISPLAY "S1 CHANGED" END-IF.
           IF P OF S2 (I) NOT = NULL DISPLAY "NOT NULL" END-IF.
           SET P OF S2 (I) TO ADDRESS OF WK.
           MOVE T OF S0 (1) TO T OF S2 (I).
           IF P OF S2 (1) NOT = PW OR P OF S2 (2) NOT = PW
              OR Q OF S2 (1) NOT = "qq" OR Q OF S2 (2) NOT = "qq"
              DISPLAY "S2 CHANGED" END-IF.
