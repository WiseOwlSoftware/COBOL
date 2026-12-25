      *>--- conformance-case
      *> id: suite02_justified_national_and_boolean
      *> rules: [GR-13.18.32.4-1, 2014-GR-13.18.32.3-1,
      *>    2002-GR-13.16.30.3-1, GR-13.18.32.4-2,
      *>    2014-GR-13.18.32.3-2, 2002-GR-13.16.30.3-2,
      *>    2002-SR-13.16.30.2-3, 2014-SR-13.18.32.2-3, SR-13.18.32.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.32.4 GR1: with JUSTIFIED "the leftmost
      *> character positions or boolean positions of the sending
      *> operand shall be truncated" when the sender is larger.
      *> GR2: when the receiver is larger, "the data is aligned at
      *> the rightmost character position or boolean position in
      *> the data item with zero fill for the leftmost boolean
      *> positions and space fill for the leftmost character
      *> positions." NJ is a national item, and BJ, BB and BN are
      *> boolean items of usage display, bit and national.
      *> A compiler that ignores the clause for national or boolean
      *> items prints NJ LEFT, 1100 and 1011.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02JNB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NJ PIC N(4) JUSTIFIED RIGHT.
       01  BJ PIC 1(4) JUSTIFIED RIGHT.
       01  BB PIC 1(4) USAGE BIT JUSTIFIED RIGHT.
       01  BN PIC 1(4) USAGE NATIONAL JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"XY" TO NJ
           IF NJ = N"  XY"
               DISPLAY "NJ RIGHT"
           ELSE
               DISPLAY "NJ LEFT"
           END-IF
           MOVE N"ABCDEF" TO NJ
           IF NJ = N"CDEF"
               DISPLAY "NJ RIGHT"
           ELSE
               DISPLAY "NJ LEFT"
           END-IF
           MOVE B"11" TO BJ BB BN
           PERFORM SHOW-P
           MOVE B"101101" TO BJ BB BN
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           EVALUATE TRUE
               WHEN BJ = B"0011" DISPLAY "BJ 0011"
               WHEN BJ = B"1100" DISPLAY "BJ 1100"
               WHEN BJ = B"1101" DISPLAY "BJ 1101"
               WHEN BJ = B"1011" DISPLAY "BJ 1011"
               WHEN OTHER DISPLAY "BJ OTHER"
           END-EVALUATE
           EVALUATE TRUE
               WHEN BB = B"0011" DISPLAY "BB 0011"
               WHEN BB = B"1100" DISPLAY "BB 1100"
               WHEN BB = B"1101" DISPLAY "BB 1101"
               WHEN BB = B"1011" DISPLAY "BB 1011"
               WHEN OTHER DISPLAY "BB OTHER"
           END-EVALUATE
           EVALUATE TRUE
               WHEN BN = B"0011" DISPLAY "BN 0011"
               WHEN BN = B"1100" DISPLAY "BN 1100"
               WHEN BN = B"1101" DISPLAY "BN 1101"
               WHEN BN = B"1011" DISPLAY "BN 1011"
               WHEN OTHER DISPLAY "BN OTHER"
           END-EVALUATE.
