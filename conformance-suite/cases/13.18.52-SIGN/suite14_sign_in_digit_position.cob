      *>--- conformance-case
      *> id: suite14_sign_in_digit_position
      *> rules: [GR-13.18.52.4-5, 2014-GR-13.18.52.3-5,
      *>    2002-GR-13.16.50.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.52.3 GR5, of a SIGN clause without the SEPARATE
      *> CHARACTER phrase: "The operational sign is presumed to be
      *> associated with the leading (or, respectively, trailing) digit
      *> position of the data item to which it applies" (a), and "The
      *> implementor defines what constitutes valid signs for data
      *> items" (b).
      *> No bytes are shown, because of b. The sign takes no position
      *> of its own: L, T and L1 are as long as their digits, and S,
      *> with the phrase, is one longer. The digit position that
      *> carries the sign keeps its digit: -12 is moved out as -12 from
      *> each, and L1, whose only digit position carries it, holds -5.
      *> A positive value and zero are held as well.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SGNDP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L  PIC S9(2) SIGN IS LEADING.
       01  T  PIC S9(2) SIGN IS TRAILING.
       01  L1 PIC S9 SIGN IS LEADING.
       01  S  PIC S9(2) SIGN IS LEADING SEPARATE.
       01  V  PIC S9(2).
       01  E1 PIC -Z9.
       01  E2 PIC -Z9.
       01  E3 PIC -9.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION LENGTH(L) = 2 AND FUNCTION LENGTH(T) = 2
               AND FUNCTION LENGTH(L1) = 1
               DISPLAY "NO POSITION OF ITS OWN"
           ELSE
               DISPLAY "POSITION ?"
           END-IF
           IF FUNCTION LENGTH(S) = 3
               DISPLAY "SEPARATE HAS ONE"
           ELSE
               DISPLAY "SEPARATE ?"
           END-IF
           MOVE -12 TO V
           MOVE -5 TO L1
           PERFORM SHOW-P
           MOVE 34 TO V
           MOVE 6 TO L1
           PERFORM SHOW-P
           MOVE 0 TO V
           MOVE 0 TO L1
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           MOVE V TO L
           MOVE V TO T
           MOVE L TO E1
           MOVE T TO E2
           MOVE L1 TO E3
           DISPLAY "[" E1 "][" E2 "][" E3 "]".
