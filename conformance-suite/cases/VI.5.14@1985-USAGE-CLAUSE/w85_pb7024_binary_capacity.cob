      *>--- conformance-case
      *> id: w85_pb7024_binary_capacity
      *> rules: [1985-GR-VI.5.14.4-3]
      *> accept: [85, 2002]
      *> requires: [2002-B.3-3]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024: the portable witness of USAGE IS BINARY. The
      *> representation, alignment and sign are the implementor's and
      *> no line reads them; the rule fixes the capacity: "Sufficient
      *> computer storage must be allocated by the implementor to
      *> contain the maximum range of values implied by the associated
      *> decimal PICTURE character-string" (§1985:VI.5.14.4 GR3).
      *>   R4, R9, R18: each item holds its PICTURE's extreme values,
      *>   9999 and -9999, 999999999 and -999999999, eighteen nines
      *>   and their negative; each value is compared in the program.
      *>   EDIT: the negative eighteen nines, moved to -9(18), shows.
      *>   CEIL: for BINARY "the largest value that can be contained in
      *>   the resultant identifier is the maximum value implied by the
      *>   associated decimal PICTURE character-string"
      *>   (§1985:VI.6.4.2 GR3): ADD 1 to 9999 in S9(4) BINARY is a
      *>   size error and the item keeps 9999 (§1985:VI.6.4.2 p2).
      *> Every value reaches the display through an edited item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85BIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B4   PIC S9(4)  USAGE IS BINARY VALUE ZERO.
       01  B9   PIC S9(9)  USAGE IS BINARY VALUE ZERO.
       01  B18  PIC S9(18) USAGE IS BINARY VALUE ZERO.
       01  E4   PIC -9(4).
       01  E18  PIC -9(18).
       01  FLG  PIC X(3) VALUE SPACES.
       01  FL2  PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "NO" TO FLG.
           MOVE 9999 TO B4.
           IF B4 = 9999
               MOVE -9999 TO B4
               IF B4 = -9999
                   MOVE "YES" TO FLG.
           DISPLAY "R4=" FLG.
           MOVE "NO" TO FLG.
           MOVE 999999999 TO B9.
           IF B9 = 999999999
               MOVE -999999999 TO B9
               IF B9 = -999999999
                   MOVE "YES" TO FLG.
           DISPLAY "R9=" FLG.
           MOVE "NO" TO FLG.
           MOVE 999999999999999999 TO B18.
           IF B18 = 999999999999999999
               MOVE -999999999999999999 TO B18
               IF B18 = -999999999999999999
                   MOVE "YES" TO FLG.
           DISPLAY "R18=" FLG.
           MOVE B18 TO E18.
           DISPLAY "EDIT=" E18.
           MOVE 9999 TO B4.
           MOVE "NO" TO FLG.
           ADD 1 TO B4
               ON SIZE ERROR MOVE "YES" TO FLG.
           MOVE "NO" TO FL2.
           IF B4 = 9999
               MOVE "YES" TO FL2.
           MOVE B4 TO E4.
           DISPLAY "CEIL=" FLG " KEEP=" FL2 " " E4.
           STOP RUN.
