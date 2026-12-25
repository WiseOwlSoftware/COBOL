      *>--- conformance-case
      *> id: r85-move-alphanumeric-edited-to-numeric-edited-control
      *> rules: [1985-GR-VI.6.19.4-3, 1985-GR-VI.6.19.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-move-alphanumeric-edited-to-numeric-edited:
      *> the sending item is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MEEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC ZZZ9.
       01  R PIC XX/XX VALUE "12/34".
       01  X PIC X(4) VALUE "0234".
       PROCEDURE DIVISION.
       P1.
           MOVE X TO E.
           DISPLAY "[" E "]".
           STOP RUN.
