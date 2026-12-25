      *>--- conformance-case
      *> id: add-1985-second-literal-nonnumeric-ok
      *> rules: [1985-SR-VI.6.6.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of add-1985-second-literal-nonnumeric: both literals
      *> are numeric. 100 + 1 + 5 is 106.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDLITOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 100.
       01  NE PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 1 5 TO N.
           MOVE N TO NE.
           DISPLAY NE.
           STOP RUN.
