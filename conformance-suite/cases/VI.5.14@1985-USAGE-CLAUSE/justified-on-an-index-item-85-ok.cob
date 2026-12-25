      *>--- conformance-case
      *> id: justified-on-an-index-item-85-ok
      *> rules: [1985-SR-VI.5.14.3-6, 1985-SR-VI.5.6.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of justified-on-an-index-item-85:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IX85JUST-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
