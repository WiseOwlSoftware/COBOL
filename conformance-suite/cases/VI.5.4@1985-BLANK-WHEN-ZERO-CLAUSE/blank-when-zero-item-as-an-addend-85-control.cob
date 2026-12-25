      *>--- conformance-case
      *> id: blank-when-zero-item-as-an-addend-85-control
      *> rules: [1985-GR-VI.5.4.4-2, 1985-SR-VI.6.6.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of blank-when-zero-item-as-an-addend-85: the item
      *> without the BLANK WHEN ZERO clause is numeric. 1 + 5 = 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZADDK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WP PIC 9(3) VALUE 5.
       01  N PIC 9(3) VALUE 1.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           ADD WP TO N.
           MOVE N TO N-E.
           DISPLAY "N=" N-E.
           STOP RUN.
