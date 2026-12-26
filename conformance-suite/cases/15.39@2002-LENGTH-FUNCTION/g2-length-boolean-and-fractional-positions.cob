      *>--- conformance-case
      *> id: g2-length-boolean-and-fractional-positions
      *> rules: [2002-RV-15.39.3-1, 2002-RV-15.39.3-6,
      *>    2014-RV-15.46.3-1, 2014-RV-15.46.3-9,
      *>    RV-15.50.4-1, RV-15.50.4-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.39.3 RV1 - "If argument-1 is a bit group item, an
      *> elementary boolean data item, a boolean literal, or a type
      *> declaration for a boolean item, the returned value is an
      *> integer equal to the length of argument-1 in boolean
      *> positions." One leg per kind (lines BG..TBIT):
      *>   BG   01 GROUP-USAGE BIT of 1(3) + 1(4); adjacent bits
      *>        (§2002:8.5.1.5.3), no filler at the end of a record that
      *>        is entirely a bit group                       -> 7
      *>   SBG  a subordinate bit group of 1(3) + 1(9); the filler that
      *>        follows it takes the level of the next item, 05 -> 12
      *>   BBIT elementary PIC 1(5) USAGE BIT                -> 5
      *>   BDSP elementary PIC 1(5) (usage display)          -> 5
      *>   BNAT elementary PIC 1(3) USAGE NATIONAL           -> 3
      *>   BLIT the boolean literal B"101101"                -> 6
      *>   TBIT TYPEDEF PIC 1(6) USAGE BIT                   -> 6
      *> A leg fails if the bit items are counted in alphanumeric
      *> positions (BG, SBG, BBIT, TBIT would give 1, 2, 1, 1) or the
      *> national boolean in bytes (BNAT 6).
      *> §2002:15.39.3 RV6 - "When the returned value is expressed as a
      *> number of alphanumeric character positions and argument-1 does
      *> not occupy an integral number of positions, the returned value
      *> is rounded to the next larger integer value." A group with no
      *> GROUP-USAGE clause is an alphanumeric group item
      *> (§2002:13.16.27.3 GR3), so its length is in alphanumeric
      *> positions (§2002:15.39.3 RV3). The filler after a bit item in
      *> an alphanumeric group is "of the same level number as the next
      *> item within that group" (§2002:8.5.1.5.3) - level 05 here, so
      *> it lies outside the level-05 group W-AG1, which therefore
      *> occupies only its one bit, less than one alphanumeric position
      *> whatever the implementor's position size:
      *>   AG1   1 bit, rounded up                           -> 1
      *> (truncating instead of rounding up gives AG1 0).
      *>   AG2   PIC X and then 1 bit: one position and a part of the
      *>         next one, rounded up                          -> 2
      *>         (truncating gives 1).
      *>   AG3   1 bit and then PIC X: the filler that brings the PIC X
      *>         to its boundary is of level 10, inside the group, which
      *>         occupies two whole positions and is not rounded -> 2
      *>         (a compiler that adds a position for every group with
      *>         a bit item gives 3).
      *> Each length is shown through the edited item WL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LEN01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-BIT IS TYPEDEF PIC 1(6) USAGE BIT.
       01  W-BG GROUP-USAGE BIT.
           05 W-BG1 PIC 1(3).
           05 W-BG2 PIC 1(4).
       01  W-R.
           05 W-SBG GROUP-USAGE BIT.
              10 W-SB1 PIC 1(3).
              10 W-SB2 PIC 1(9).
           05 W-RX  PIC X.
       01  W-BBIT   PIC 1(5) USAGE BIT.
       01  W-BDSP   PIC 1(5).
       01  W-BNAT   PIC 1(3) USAGE NATIONAL.
       01  W-A1.
           05 W-AG1.
              10 W-AB1 PIC 1 USAGE BIT.
           05 W-AX  PIC X.
       01  W-A2.
           05 W-AG2.
              10 W-AX2 PIC X.
              10 W-AB2 PIC 1 USAGE BIT.
           05 W-AY2 PIC X.
       01  W-A3.
           05 W-AG3.
              10 W-AB3 PIC 1 USAGE BIT.
              10 W-AX3 PIC X.
           05 W-AY3 PIC X.
       01  WL       PIC Z9.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE FUNCTION LENGTH(W-BG) TO WL
           DISPLAY "BG=" WL
           MOVE FUNCTION LENGTH(W-SBG) TO WL
           DISPLAY "SBG=" WL
           MOVE FUNCTION LENGTH(W-BBIT) TO WL
           DISPLAY "BBIT=" WL
           MOVE FUNCTION LENGTH(W-BDSP) TO WL
           DISPLAY "BDSP=" WL
           MOVE FUNCTION LENGTH(W-BNAT) TO WL
           DISPLAY "BNAT=" WL
           MOVE FUNCTION LENGTH(B"101101") TO WL
           DISPLAY "BLIT=" WL
           MOVE FUNCTION LENGTH(T-BIT) TO WL
           DISPLAY "TBIT=" WL
           MOVE FUNCTION LENGTH(W-AG1) TO WL
           DISPLAY "AG1=" WL
           MOVE FUNCTION LENGTH(W-AG2) TO WL
           DISPLAY "AG2=" WL
           MOVE FUNCTION LENGTH(W-AG3) TO WL
           DISPLAY "AG3=" WL
           STOP RUN.
