      *>--- conformance-case
      *> id: r85-value-list-at-a-data-item-control
      *> rules: [1985-GR-VI.5.15.5-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-value-list-at-a-data-item: the item has one
      *> literal and its condition-name has the list (§1985:VI.5.15.5
      *> GR2). N holds 1, so C is true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R5VLIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
           88  C VALUE 1 2.
       PROCEDURE DIVISION.
       P1.
           IF C DISPLAY "C" ELSE DISPLAY "NOT C".
           STOP RUN.
