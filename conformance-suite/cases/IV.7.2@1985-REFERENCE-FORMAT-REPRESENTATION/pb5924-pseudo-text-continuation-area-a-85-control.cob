      *>--- conformance-case
      *> id: pb5924-pseudo-text-continuation-area-a-85-control
      *> rules: [1985-SR-IV.7.2.5-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-pseudo-text-continuation-area-a-85: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSCA-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ABCD PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       P1.
           REPLACE ==SHOW-IT== BY
               ==DISPLAY WS-AB
      -    CD==.
           SHOW-IT.
           STOP RUN.
