      *>--- conformance-case
      *> id: g2002-alnum-literal-zero-length-quote-control
      *> rules: [2002-FMT-8.3.1.2.1.1, 2002-SR-8.3.1.2.1.2-1,
      *>    1985-SR-IV.4.2.2.2.1-p1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> g2002-alnum-literal-zero-length-quote:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALN02-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A"
           STOP RUN.
