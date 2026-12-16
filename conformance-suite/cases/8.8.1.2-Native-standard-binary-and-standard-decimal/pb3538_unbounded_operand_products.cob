      *>--- conformance-case
      *> id: pb3538_unbounded_operand_products
      *> rules: [GR-8.8.1.2-3, GR-14.7.4.3-2, GR-14.7.5-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB3538's sibling arms under native arithmetic: a value
      *> only bounded by its carrier (a function result) or by the
      *> magnitude of its operands' PICTUREs, as an operand of a product,
      *> a subscript and a DIVIDE REMAINDER back-multiply. Expressions
      *> evaluate left to right and the result truncates into the
      *> receiver; a size error is licensed only for a value outside
      *> the receiver or the intermediate's range (§2002:14.6.4 GR3,
      *> GR4), and no value here is near either:
      *>   MEAN3  MEAN(1.5 2) = 1.75, cubed 5.359375, stored 5.3593;
      *>   SUB    TE (8 / 2 / 2 / 2 / 2 * 6 + 1) = TE (4) = 4;
      *>   DREM   8 / 3 = 2 remainder 2 (§2002:14.8.11.3 GR6, GR7) with
      *>          a BINARY quotient receiver.
      *> Every result goes to a numeric-edited item before DISPLAY.
      *> Why each leg can fail: a product of three scale-18 function
      *> values multiplied at scale 54 ends the run unit with
      *> EC-SIZE-OVERFLOW; the subscript's nested quotients compound
      *> their scale like any other (kb/Work PB3538); and the
      *> remainder's back-multiply must stay exact.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3538UNB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9 VALUE 8.
       01 B    PIC 9 VALUE 2.
       01 T    PIC 9 VALUE 3.
       01 F    PIC 9V9(18) VALUE 1.5.
       01 G    PIC 9V9(18) VALUE 2.
       01 Q5   PIC S9(4) BINARY VALUE 0.
       01 R    PIC 9(4)V9(4) VALUE 0.
       01 RM   PIC 9(4)V9(4) VALUE 0.
       01 TB.
          05 TE PIC 9 OCCURS 5.
       01 E8   PIC Z(3)9.9(4).
       01 EQ   PIC -(4)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO TE (1). MOVE 2 TO TE (2). MOVE 3 TO TE (3).
           MOVE 4 TO TE (4). MOVE 5 TO TE (5).
           COMPUTE R = FUNCTION MEAN (F G) * FUNCTION MEAN (F G)
               * FUNCTION MEAN (F G).
           MOVE R TO E8.
           DISPLAY "MEAN3 " E8.
           MOVE TE (A / B / B / B / B * 6 + 1) TO R.
           MOVE R TO E8.
           DISPLAY "SUB " E8.
           DIVIDE A BY T GIVING Q5 REMAINDER RM.
           MOVE Q5 TO EQ.
           MOVE RM TO E8.
           DISPLAY "DREM " EQ " " E8.
           STOP RUN.
