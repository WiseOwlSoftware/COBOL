      *>--- conformance-case
      *> id: extreme_class_conditions_of_binary_float_items
      *> rules: [GR-8.8.4.4.4-3, 2014-GR-8.8.4.1.3.3-3]
      *> accept: {from: 2014}
      *> requires: [A.3-17]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.4.4 GR3 g) and m) (§2014:8.8.4.1.3.3 GR3), of
      *> items of a standard floating-point usage, which have no
      *> PICTURE clause. FARTHEST-FROM-ZERO: the content is "the
      *> numeric value farthest from zero that may be contained in that
      *> data item, whether that value is positive or negative";
      *> NEAREST-TO-ZERO: "the nonzero numeric value nearest to zero".
      *> SET CONTENT stores these values. F has 32 bits and G 64; the
      *> columns are FARTHEST and NEAREST of F, then of G. The last
      *> line stores in G the extreme of F, which is not the extreme of
      *> G. Fails if the extremes are those of a PICTURE clause, if one
      *> sign alone is an extreme, or if both usages have the extremes
      *> of one of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BINEXTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F USAGE FLOAT-BINARY-32.
       01  G USAGE FLOAT-BINARY-64.
       01  A PIC X(4).
       PROCEDURE DIVISION.
       M-P.
           SET CONTENT OF F G TO FARTHEST-FROM-ZERO SIGN POSITIVE
           PERFORM CLASSES
           DISPLAY "FARTHEST  " A
           SET CONTENT OF F G TO FARTHEST-FROM-ZERO SIGN NEGATIVE
           PERFORM CLASSES
           DISPLAY "-FARTHEST " A
           SET CONTENT OF F G TO NEAREST-TO-ZERO SIGN POSITIVE
           PERFORM CLASSES
           DISPLAY "NEAREST   " A
           SET CONTENT OF F G TO NEAREST-TO-ZERO SIGN NEGATIVE
           PERFORM CLASSES
           DISPLAY "-NEAREST  " A
           MOVE 1.5 TO F G
           PERFORM CLASSES
           DISPLAY "1.5       " A
           MOVE 0 TO F G
           PERFORM CLASSES
           DISPLAY "0         " A
           SET CONTENT OF F TO FARTHEST-FROM-ZERO SIGN POSITIVE
           MOVE F TO G
           PERFORM CLASSES
           DISPLAY "F IN G    " A
           STOP RUN.
       CLASSES.
           MOVE "NNNN" TO A
           IF F IS FARTHEST-FROM-ZERO MOVE "Y" TO A (1:1) END-IF
           IF F IS NEAREST-TO-ZERO MOVE "Y" TO A (2:1) END-IF
           IF G IS FARTHEST-FROM-ZERO MOVE "Y" TO A (3:1) END-IF
           IF G IS NEAREST-TO-ZERO MOVE "Y" TO A (4:1) END-IF.
