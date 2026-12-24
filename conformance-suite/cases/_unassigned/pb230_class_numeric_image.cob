      *>--- conformance-case
      *> id: pb230_class_numeric_image
      *> rules: []
      *> accept: [2002]
      *> requires: [2002-B.3-3, 2002-B.3-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> PB230 - the NUMERIC class condition over a numeric item, keyed on the item's USAGE (§2002:8.8.4.1.3.3 GR2a).
      *> The DISPLAY items are also tested through a CHARACTER WINDOW (a REDEFINES view) that can hold content which
      *> fails the test:
      *>   GR2a 1.a (display) the condition is true if the sign agrees with the data description and "the content,
      *>          except for the operational sign, consists entirely of the characters 0, 1, 2, 3, ..., 9";
      *>   GR2a 1.b (any other usage) it is true if the content "consists entirely of a valid representation for the
      *>          usage" and the value is within the range the PICTURE implies.
      *> DERIVATIONS for the two NO answers. Zoned "AB1": A and B are not among 0-9. Signed S9(3) holding "1AB":
      *> position 2, "A", is a digit position under any placement of the operational sign, and it is not a digit.
      *> The packed and binary items are tested only on a value a MOVE stored, which is a valid representation within
      *> the PICTURE's range; a byte image written through a window is not tested, as the representation of those
      *> usages is the implementor's (§2002:13.16.58.3 GR4, GR10).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB230CLASSIMG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GZ.
          05 Z PIC 9(3).
       01 XZ REDEFINES GZ PIC X(3).
       01 GS.
          05 S PIC S9(3).
       01 XS REDEFINES GS PIC X(3).
       01 GP.
          05 P PIC 9(3) PACKED-DECIMAL.
       01 GB.
          05 BN PIC 9(3) BINARY.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 123 TO Z.
           IF Z IS NUMERIC
               DISPLAY "zoned 123 YES"
           ELSE
               DISPLAY "zoned 123 NO"
           END-IF.
           MOVE "AB1" TO XZ.
           IF Z IS NUMERIC
               DISPLAY "zoned AB1 YES"
           ELSE
               DISPLAY "zoned AB1 NO"
           END-IF.
           MOVE -12 TO S.
           IF S IS NUMERIC
               DISPLAY "signed -12 YES"
           ELSE
               DISPLAY "signed -12 NO"
           END-IF.
           MOVE "1AB" TO XS.
           IF S IS NUMERIC
               DISPLAY "signed 1AB YES"
           ELSE
               DISPLAY "signed 1AB NO"
           END-IF.
           MOVE 123 TO P.
           IF P IS NUMERIC
               DISPLAY "packed 123 YES"
           ELSE
               DISPLAY "packed 123 NO"
           END-IF.
           MOVE 123 TO BN.
           IF BN IS NUMERIC
               DISPLAY "binary 123 YES"
           ELSE
               DISPLAY "binary 123 NO"
           END-IF.
           STOP RUN.
