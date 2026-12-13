      *>--- conformance-case
      *> id: w85_pb7024_computational_values
      *> rules: [1985-GR-VI.5.14.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7024: the portable witness of USAGE IS
      *> COMPUTATIONAL. "a radix and format specified by the
      *> implementor is used to represent a numeric item"
      *> (§1985:VI.5.14.4 GR4): the representation and alignment are
      *> the implementor's and no line reads them, nor the largest
      *> value the item can hold (no size error is provoked). What no
      *> implementor changes: the item is a numeric item of its
      *> PICTURE (§1985:VI.5.14.3 SR3), and the USAGE clause "does not
      *> affect the use of the data item" (§1985:VI.5.14.4 GR2).
      *>   HOLD: an S9(4) COMPUTATIONAL item takes -1234 and 1234 by
      *>   MOVE and compares equal to each.
      *>   ARITH: 1234 + 4321 = 5555 and 5555 - 7000 = -1445, by ADD
      *>   and SUBTRACT into the item, shown through -9(4).
      *>   COMP: COMP, "an abbreviation for COMPUTATIONAL"
      *>   (§1985:VI.5.14.3 SR4), behaves alike: MOVE -1445 from the
      *>   COMPUTATIONAL item, compare, show.
      *>   MIX: COMPUTE with a COMPUTATIONAL and a DISPLAY operand,
      *>   (-1445 * 2) + 3000 = 110, into a COMPUTATIONAL receiver.
      *> Every value reaches the display through an edited item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CU   PIC S9(4) USAGE IS COMPUTATIONAL VALUE ZERO.
       01  CC   PIC S9(4) USAGE IS COMP VALUE ZERO.
       01  CR   PIC S9(4) COMPUTATIONAL VALUE ZERO.
       01  DN   PIC 9(4) VALUE 3000.
       01  E4   PIC -9(4).
       01  FLG  PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "NO" TO FLG.
           MOVE -1234 TO CU.
           IF CU = -1234
               MOVE 1234 TO CU
               IF CU = 1234
                   MOVE "YES" TO FLG.
           DISPLAY "HOLD=" FLG.
           ADD 4321 TO CU.
           MOVE CU TO E4.
           DISPLAY "ADD=" E4.
           SUBTRACT 7000 FROM CU.
           MOVE CU TO E4.
           DISPLAY "SUB=" E4.
           MOVE "NO" TO FLG.
           MOVE CU TO CC.
           IF CC = -1445
               MOVE "YES" TO FLG.
           MOVE CC TO E4.
           DISPLAY "COMP=" FLG " " E4.
           COMPUTE CR = CC * 2 + DN.
           MOVE CR TO E4.
           DISPLAY "MIX=" E4.
           STOP RUN.
