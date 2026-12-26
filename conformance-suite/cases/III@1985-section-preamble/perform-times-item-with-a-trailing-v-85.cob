      *>--- conformance-case
      *> id: perform-times-item-with-a-trailing-v-85
      *> rules: [1985-GR-III.2-L2.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:III.2 GRL2.2: an integer is "A numeric data item defined
      *> in the Data Division that does not include any digit positions
      *> to the right of the decimal point." The PICTURE of N is 99V:
      *> the symbol V stands behind the last digit position, so no
      *> digit position follows the point, and N is an integer. PERFORM
      *> TIMES requires one, and P1 is executed three times. Fails if
      *> an item is taken for no integer because its PICTURE holds the
      *> symbol V.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTIMV85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99V VALUE 3.
       01  CNT PIC 99 VALUE 0.
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM P1 N TIMES.
           MOVE CNT TO CNT-E.
           DISPLAY "TIMES" CNT-E.
           STOP RUN.
       P1.
           ADD 1 TO CNT.
