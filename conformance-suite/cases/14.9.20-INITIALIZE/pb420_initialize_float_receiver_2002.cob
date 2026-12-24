      *>--- conformance-case
      *> id: pb420_initialize_float_receiver_2002
      *> rules: [GR-14.9.20.4-4, GR-14.9.20.4-6]
      *> accept: [2002]
      *> requires: [2002-B.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: FLOAT-SHORT and FLOAT-LONG are no usages of the 1985 USAGE format
      *>   (§1985:VI.5.14.2), so at 1985 the program is not standard source; at 2002 every line
      *>   below is derived from the rules.
      *>
      *> kb/Work PB420 - the IMPLICIT MOVE of INITIALIZE into a FLOATING-POINT receiver: one float
      *> leaf anywhere in the group must take the same MOVE an explicit statement would, never abort
      *> the run unit.
      *>
      *> THE RULE. §2002:14.8.19.3 GR4: "Whether identifier-1 references an elementary item or a group
      *> item, the effect of the execution of the INITIALIZE statement is as though a series of implicit
      *> MOVE or SET statements, each of which has an elementary data item as its receiving operand, were
      *> executed." It then splits on the RECEIVER's category and on nothing else: "If the category of a
      *> receiving-operand is data-pointer, object-reference, or program-pointer, the implicit statement
      *> is: SET receiving-operand TO sending-operand. Otherwise, the implicit statement is: MOVE
      *> sending-operand TO receiving-operand." A FLOAT-SHORT/FLOAT-LONG item is class and category
      *> numeric, so it takes the MOVE arm: the same conversion and the same store as
      *> `MOVE <the same sender> TO <it>`.
      *> Each float result is moved to the numeric-edited E-1/E-2 (PIC Z9.99) before DISPLAY, so the
      *> printed form is fixed by a picture, not by the implementor's DISPLAY conversion of a float
      *> item (§2002:14.8.10.3 GR1). 7.5, 4.25, 3.5 and 0 are exact in a binary or decimal float.
      *>
      *> EXPECTED, DERIVED FROM THE RULE BEFORE THE RUN:
      *>   T1  REPLACING NUMERIC DATA BY 7.5 - GR5c2 makes all three numeric leaves receiving-operands
      *>       and GR6b makes literal-1 the sender. The implicit MOVE into F1 (FLOAT-SHORT) and F2
      *>       (FLOAT-LONG) stores 7.5; into N (PIC 9(3)) it aligns by decimal point and truncates the
      *>       fraction -> " 7.50", " 7.50", "  7".
      *>   T2  REPLACING NUMERIC DATA BY S, an identifier-2 sender (FLOAT-LONG holding 4.25). Same GR6b
      *>       arm, the other operand form -> " 4.25", " 4.25", "  4".
      *>   T3  the bare form: no VALUE and no REPLACING phrase, so GR5c4 makes every possible
      *>       receiving-operand one, and GR6c's table gives a NUMERIC receiver "Figurative constant
      *>       ZEROES" -> " 0.00", " 0.00", "  0".
      *>   T4  a TABLE of FLOAT-LONG. GR5b2: "If the elementary data item is a table element, each
      *>       occurrence of the elementary data item is a possible receiving-operand" -> every
      *>       occurrence takes 3.5.
      *>   T5  the BYTE IDENTITY: W holds the bytes of group R after an explicit `MOVE 3.5` into both
      *>       leaves (an alphanumeric group move, padded with spaces); the INITIALIZE then re-deposits
      *>       into the same leaves, and R compared with W (a group is compared as an alphanumeric item,
      *>       the shorter operand padded with spaces, §2002:8.8.4.1.1) is equal when the implicit MOVE
      *>       left exactly the bytes the explicit one did -> MATCH.
      *>   T6  ACCEPT's transfer is "according to the rules for the MOVE statement" (§2002:14.8.1.3
      *>       GR6), and DAY-OF-WEEK is an unsigned integer 1 (Monday) through 7 (Sunday)
      *>       (§2002:14.8.1.3 GR12), so a float receiver holds a value in that closed range on every
      *>       day the test can run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB420FL85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE FLOAT-LONG.
       01 G.
          05 F1 USAGE FLOAT-SHORT.
          05 F2 USAGE FLOAT-LONG.
          05 N PIC 9(3).
       01 T.
          05 TE OCCURS 3 TIMES USAGE FLOAT-LONG.
       01 R.
          05 RF1 USAGE FLOAT-LONG.
          05 RF2 USAGE FLOAT-SHORT.
       01 W PIC X(64).
       01 DW USAGE FLOAT-LONG.
       01 N-E PIC ZZ9.
       01 E-1 PIC Z9.99.
       01 E-2 PIC Z9.99.
       01 E-3 PIC Z9.99.
       PROCEDURE DIVISION.
       MAIN.
           INITIALIZE G REPLACING NUMERIC DATA BY 7.5.
           PERFORM SHOW-G
           DISPLAY "T1=[" E-1 "][" E-2 "][" N-E "]".
           MOVE 4.25 TO S.
           INITIALIZE G REPLACING NUMERIC DATA BY S.
           PERFORM SHOW-G
           DISPLAY "T2=[" E-1 "][" E-2 "][" N-E "]".
           INITIALIZE G.
           PERFORM SHOW-G
           DISPLAY "T3=[" E-1 "][" E-2 "][" N-E "]".
           INITIALIZE T REPLACING NUMERIC DATA BY 3.5.
           MOVE TE (1) TO E-1
           MOVE TE (2) TO E-2
           MOVE TE (3) TO E-3
           DISPLAY "T4=[" E-1 "][" E-2 "][" E-3 "]".
           MOVE 3.5 TO RF1.
           MOVE 3.5 TO RF2.
           MOVE R TO W.
           MOVE 0 TO RF1.
           MOVE 0 TO RF2.
           INITIALIZE R REPLACING NUMERIC DATA BY 3.5.
           IF R = W
               DISPLAY "T5=[MATCH]"
           ELSE
               DISPLAY "T5=[DIFFER]"
           END-IF.
           ACCEPT DW FROM DAY-OF-WEEK.
           IF DW >= 1 AND DW <= 7
               DISPLAY "T6=[IN-RANGE]"
           ELSE
               DISPLAY "T6=[OUT-OF-RANGE]"
           END-IF.
           STOP RUN.
       SHOW-G.
           MOVE F1 TO E-1
           MOVE F2 TO E-2
           MOVE N TO N-E.
