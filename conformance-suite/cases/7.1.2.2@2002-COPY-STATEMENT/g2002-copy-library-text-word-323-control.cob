      *>--- conformance-case
      *> id: g2002-copy-library-text-word-323-control
      *> rules: [2002-SR-7.1.2.2-11]
      *> accept: [2002]
      *> files: [G2CWG.cpy]
      *> source-format: fixed
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CWG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC N(160).
       PROCEDURE DIVISION.
       MAIN-P.
           COPY G2CWG.
           DISPLAY "OK"
           STOP RUN.
