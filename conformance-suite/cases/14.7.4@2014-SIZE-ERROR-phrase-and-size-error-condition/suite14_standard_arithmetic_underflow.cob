      *>--- conformance-case
      *> id: suite14_standard_arithmetic_underflow
      *> rules: [2014-GR-14.7.4-6, 2002-GR-14.6.4-4]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:14.7.4 GR6: "when an arithmetic operation on the
      *> intermediate data item would cause the new value to be outside
      *> of the allowed range"
      *> §2014:8.8.1.3.1 GR2: "Underflow is treated as a SIZE ERROR and
      *> is not rounded to zero."
      *> 10 ** -1800 is nearer to zero than 10 ** -999, the least
      *> magnitude of a standard intermediate data item, so the size
      *> error condition exists although the whole expression would give
      *> 1. 10 ** -900 is in the range and its product with 10 ** 900 is
      *> 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9WUC3C.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4) VALUE 7.
       01 E PIC 9(4)/.
       01 T PIC 9(4) VALUE 900.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = 1 / 10 ** T / 10 ** T * 10 ** T * 10 ** T
               ON SIZE ERROR DISPLAY "UNDERFLOW"
               NOT ON SIZE ERROR DISPLAY "STORED"
           END-COMPUTE
           MOVE R TO E
           DISPLAY E
           COMPUTE R = 1 / 10 ** T * 10 ** T
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "STORED"
           END-COMPUTE
           MOVE R TO E
           DISPLAY E
           STOP RUN.
