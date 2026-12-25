      *>--- conformance-case
      *> id: reserved-word-in-no-place-of-the-format-85-control
      *> rules: [1985-SR-IV.4.2.2.1.3-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of reserved-word-in-no-place-of-the-format-85: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVPLACE-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A".
           STOP RUN.
