      *>--- conformance-case
      *> id: copy-within-a-copy-statement-control
      *> rules: [SR-7.2.3.3-1, 2014-SR-7.2.2.2-1, 2002-SR-7.1.2.2-1]
      *> accept: {from: 2002}
      *> files: [CPWHOLE.cpy, CPWORD.cpy]
      *> source-format: fixed
      *>---
      *> The control of copy-within-a-copy-statement:
      *> the same program without the violation. It marks a line that
      *> holds the same element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPTWOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     COPY CPWHOLE REPLACING ==AA== BY ==BB==.
       01 OWN PIC X.
       COPY CPWORD.
       PROCEDURE DIVISION.
           DISPLAY "TEXT"
           DISPLAY CC-X
           STOP RUN.
