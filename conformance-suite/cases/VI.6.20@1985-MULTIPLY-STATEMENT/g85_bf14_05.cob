      *>--- conformance-case
      *> id: g85_bf14_05
      *> rules: [1985-GR-VI.6.20.4-1, 1985-GR-VI.6.20.4-2, 1985-GR-VI.6.20.4-3,
      *>    2014-FMT-14.9.25.1, 1985-FMT-VI.6.20.2,
      *>    2002-GR-14.8.25.3-2, 2014-GR-14.9.25.3-2,
      *>    GR-14.9.26.4-2, 2002-FMT-14.8.25.1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.20.4 GR1 - format 1: identifier-1 is stored in a
      *> temporary that multiplies each identifier-2 left to right. L1
      *> (09 12 15) fails if A is re-read after it becomes 09 (36, 45).
      *> §1985:VI.6.20.4 GR2 - format 2: the product is stored in each
      *> identifier-3. L2 fails if a receiver is skipped; L3 if a numeric
      *> edited receiver is not filled; L4 if V, an operand and a receiver,
      *> is stored before the product reaches X.
      *> §1985:VI.6.20.4 GR3 - the ROUNDED, ON SIZE ERROR, multiple-result
      *> and scope paragraphs apply to MULTIPLY (§1985:VI.6.4.1,
      *> §1985:VI.6.4.2, §1985:VI.6.4.6, scope of statements IV-40).
      *> L5 fails without rounding (4); L6/L7 if the size
      *> error on W is missed, W is changed, or P (no size error) is not
      *> stored; L8 if NOT ON SIZE ERROR is not taken; L9 if END-MULTIPLY
      *> does not end the conditional MULTIPLY inside the IF.
      *> L10, GR1 again (§1985:VI.6.20.4 GR1): "in the left-to-right
      *> order in which identifier-2 is
      *> specified": I is 2 when T (I) is multiplied, so the second
      *> digit of TG, 4, becomes 8. In another order the first digit
      *> becomes 2 (243).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1405.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 3.
       01 B PIC 99 VALUE 4.
       01 C PIC 99 VALUE 5.
       01 X PIC 99 VALUE 0.
       01 Y PIC 99 VALUE 0.
       01 ED PIC ZZ9.
       01 V PIC 9 VALUE 3.
       01 V2 PIC 9 VALUE 3.
       01 P PIC 99 VALUE 5.
       01 W PIC 99 VALUE 50.
       01 I PIC 9 VALUE 1.
       01 TG VALUE "143".
          05 T PIC 9 OCCURS 3 TIMES.
       01  A-E PIC Z9.
       01  B-E PIC Z9.
       01  C-E PIC Z9.
       01  X-E PIC Z9.
       01  Y-E PIC Z9.
       01  V-E PIC X.
       01  V2-E PIC X.
       01  P-E PIC Z9.
       01  W-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MULTIPLY A BY A B C.
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           DISPLAY "L1 " A-E " " B-E " " C-E.
           MULTIPLY 6 BY 7 GIVING X Y.
           MOVE X TO X-E
           MOVE Y TO Y-E
           DISPLAY "L2 " X-E " " Y-E.
           MULTIPLY 3 BY 4 GIVING ED.
           DISPLAY "L3 " ED.
           MULTIPLY V BY 3 GIVING V X.
           MOVE V TO V-E
           MOVE X TO X-E
           DISPLAY "L4 " V-E " " X-E.
           MULTIPLY 1.5 BY V2 ROUNDED.
           MOVE V2 TO V2-E
           DISPLAY "L5 " V2-E.
           MULTIPLY 10 BY P W
               ON SIZE ERROR DISPLAY "L6 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L6 NO SIZE ERROR"
           END-MULTIPLY.
           MOVE P TO P-E
           MOVE W TO W-E
           DISPLAY "L7 " P-E " " W-E.
           MULTIPLY 2 BY 4 GIVING X
               ON SIZE ERROR DISPLAY "L8 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "L8 NO SIZE ERROR"
           END-MULTIPLY.
           IF X = 8
               MULTIPLY 2 BY X
                   ON SIZE ERROR DISPLAY "L9 SIZE ERROR"
               END-MULTIPLY
               MOVE X TO X-E
               DISPLAY "L9 " X-E
           END-IF.
           MULTIPLY 2 BY I T (I).
           DISPLAY "L10 " TG.
           STOP RUN.
