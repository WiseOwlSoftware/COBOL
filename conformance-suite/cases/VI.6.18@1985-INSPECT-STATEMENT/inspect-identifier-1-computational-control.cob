      *>--- conformance-case
      *> id: inspect-identifier-1-computational-control
      *> rules: [1985-SR-VI.6.18.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> inspect-identifier-1-computational:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPCOMP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(4) USAGE COMPUTATIONAL VALUE 1.
       01 Y PIC 9(4) VALUE 1.
       01 C1 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT Y TALLYING C1 FOR ALL "1".
           DISPLAY "OK".
           STOP RUN.
