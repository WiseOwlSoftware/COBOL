      *>--- conformance-case
      *> id: string-delimited-by-a-computational-item-control
      *> rules: [1985-SR-VI.6.25.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of string-delimited-by-a-computational-item: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRDCOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X(5) VALUE SPACES.
       01  D PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING "123" DELIMITED BY D INTO R.
           DISPLAY R.
           STOP RUN.
