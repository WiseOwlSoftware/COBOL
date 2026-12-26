      *>--- conformance-case
      *> id: extreme_class_conditions_of_a_decimal_float_item
      *> rules: [GR-8.8.4.4.4-3, 2014-GR-8.8.4.1.3.3-3,
      *>    2014-SR-8.8.4.1.3.2-6, SR-8.8.4.4.3-6]
      *> accept: {from: 2014}
      *> requires: [A.3-3, A.3-19]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.4.4 GR3 g), l) and m) (§2014:8.8.4.1.3.3 GR3), of
      *> an item that has no PICTURE clause. FARTHEST-FROM-ZERO: the
      *> content is "the numeric value farthest from zero that may be
      *> contained in that data item, whether that value is positive or
      *> negative"; NEAREST-TO-ZERO: "the nonzero numeric value nearest
      *> to zero". SET CONTENT stores these values.
      *> IN-ARITHMETIC-RANGE: the content "is neither farther from zero
      *> nor closer to zero than is permitted for the form of an
      *> intermediate data item appropriate to the mode of arithmetic
      *> in effect". With standard-decimal arithmetic such an item
      *> holds every value of the 128-bit basic decimal format
      *> (§2023:8.8.1.5.2; §2014:8.8.1.5.1), so each finite value of a
      *> FLOAT-DECIMAL-34 item is within the range, its extremes too.
      *> The columns: FARTHEST, NEAREST, IN RANGE. Fails if the
      *> extremes are those of a PICTURE clause, or if the range is
      *> that of standard-binary arithmetic, which ends near 1.2E+4932.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D34EXTR.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F USAGE FLOAT-DECIMAL-34.
       01  A PIC X(3).
       PROCEDURE DIVISION.
       M-P.
           SET CONTENT OF F TO FARTHEST-FROM-ZERO SIGN POSITIVE
           PERFORM CLASSES
           DISPLAY "FARTHEST  " A
           SET CONTENT OF F TO FARTHEST-FROM-ZERO SIGN NEGATIVE
           PERFORM CLASSES
           DISPLAY "-FARTHEST " A
           SET CONTENT OF F TO NEAREST-TO-ZERO SIGN POSITIVE
           PERFORM CLASSES
           DISPLAY "NEAREST   " A
           SET CONTENT OF F TO NEAREST-TO-ZERO SIGN NEGATIVE
           PERFORM CLASSES
           DISPLAY "-NEAREST  " A
           MOVE 1.5 TO F
           PERFORM CLASSES
           DISPLAY "1.5       " A
           MOVE 0 TO F
           PERFORM CLASSES
           DISPLAY "0         " A
           STOP RUN.
       CLASSES.
           MOVE "NNN" TO A
           IF F IS FARTHEST-FROM-ZERO MOVE "Y" TO A (1:1) END-IF
           IF F IS NEAREST-TO-ZERO MOVE "Y" TO A (2:1) END-IF
           IF F IS IN-ARITHMETIC-RANGE MOVE "Y" TO A (3:1) END-IF.
