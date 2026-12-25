      *>--- conformance-case
      *> id: string-of-an-item-of-a-computational-group-control
      *> rules: [1985-SR-VI.6.25.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of string-of-an-item-of-a-computational-group: the
      *> same program without the USAGE clause of the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRGCOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X(5) VALUE SPACES.
       01  C.
           05  C1 PIC 99 VALUE 12.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING C1 DELIMITED BY SIZE INTO R.
           DISPLAY R.
           STOP RUN.
