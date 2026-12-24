      *>--- conformance-case
      *> id: numeric_data_items_of_several_kinds
      *> rules: [GR-8.5.2.12-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.2.12: an elementary item numeric by its PICTURE, one
      *> of usage BINARY-LONG, a numeric function and an integer
      *> function are of category numeric, and "Such an item is
      *> referred to as a numeric data item." The places used here take
      *> a numeric data item: an operand of ADD and of an arithmetic
      *> expression, the sender of a MOVE to a numeric-edited item. The
      *> sum is 5 + 7 + 3 + 2 = 17. The class condition NUMERIC is true
      *> of the item N, and is false of the alphanumeric item X.
      *> Fails if one of these items is not taken as a numeric data
      *> item: it is refused, or its value is not in the sum.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BNUMI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N    PIC S9(3) VALUE 5.
       01  B    USAGE BINARY-LONG VALUE 7.
       01  R    PIC S9(4) VALUE 0.
       01  X    PIC X(3) VALUE "ABC".
       01  E    PIC -(4)9.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD N B TO R
           MOVE R TO E
           DISPLAY E
           COMPUTE R = R + FUNCTION ABS (-3)
               + FUNCTION INTEGER (2.5)
           MOVE R TO E
           DISPLAY E
           MOVE B TO E
           DISPLAY E
           MOVE FUNCTION INTEGER (-2.5) TO E
           DISPLAY E
           IF N IS NUMERIC
               DISPLAY "N IS NUMERIC"
           ELSE
               DISPLAY "N IS NOT NUMERIC"
           END-IF
           IF X IS NUMERIC
               DISPLAY "X IS NUMERIC"
           ELSE
               DISPLAY "X IS NOT NUMERIC"
           END-IF
           STOP RUN.
