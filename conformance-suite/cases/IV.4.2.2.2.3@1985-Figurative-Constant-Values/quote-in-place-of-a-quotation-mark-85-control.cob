      *>--- conformance-case
      *> id: quote-in-place-of-a-quotation-mark-85-control
      *> rules: [1985-GR-IV.4.2.2.2.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of quote-in-place-of-a-quotation-mark-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QBOUND-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABD" TO X.
           DISPLAY X.
           STOP RUN.
