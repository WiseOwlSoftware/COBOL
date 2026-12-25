      *>--- conformance-case
      *> id: g2-concat-national-161-control
      *> rules: [2002-SR-8.8.3.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> g2-concat-national-161:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAT04-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC N(170) VALUE
           N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
           & N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
           & N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
           & N"BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
