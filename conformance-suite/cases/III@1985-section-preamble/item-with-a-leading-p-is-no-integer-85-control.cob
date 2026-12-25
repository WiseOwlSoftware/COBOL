      *>--- conformance-case
      *> id: item-with-a-leading-p-is-no-integer-85-control
      *> rules: [1985-GR-III.2-L2.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of item-with-a-leading-p-is-no-integer-85: the
      *> same program without the violation. The digit of G, PICTURE
      *> 9P, stands to the left of the point, and G is 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEADP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F PIC P9 VALUE .01.
       01  G PIC 9P VALUE 10.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 G TIMES.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
