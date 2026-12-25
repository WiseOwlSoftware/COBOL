      *>--- conformance-case
      *> id: group-value-justified-item-two-levels-down-control
      *> rules: [SR-13.18.63.3-14, 2002-SR-13.16.61.2-12,
      *>    2014-SR-13.18.63.2-13, 1985-GR-VI.5.15.6-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of group-value-justified-item-two-levels-down: J
      *> has no JUSTIFIED clause. J and K hold the parts of the group's
      *> value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GVJ2LVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G VALUE "ABCD".
           05  H.
               10  J PIC X(2).
               10  K PIC X(2).
       PROCEDURE DIVISION.
       P1.
           DISPLAY J.
           DISPLAY K.
           STOP RUN.
