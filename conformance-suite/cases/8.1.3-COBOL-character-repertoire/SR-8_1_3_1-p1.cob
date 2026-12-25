      *>--- conformance-case
      *> id: SR-8_1_3_1-p1
      *> rules: [SR-8.1.3.1-p1, 2014-SR-8.1.2-p1, 2002-SR-8.1.2-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: SR-8_1_3_1-p1-control
      *> source-format: fixed
      *>---
      *> §2023:8.1.3.1 p1: the fullwidth digit U+FF14 in hexadecimal literal
      *> content is no character of the COBOL character repertoire.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R813A.
       PROCEDURE DIVISION.
       MAIN-P.
      *> line 8 follows
<<         DISPLAY X"４1".
           STOP RUN.
