      *>--- conformance-case
      *> id: reference-modification-of-a-computational-item-control
      *> rules: [1985-SR-IV.4.3.8.4.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> reference-modification-of-a-computational-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMCOMP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC 9(4) USAGE COMP VALUE 1.
       01 D PIC 9(4) VALUE 1.
       01 X PIC X(2) VALUE SPACE.
       01 N PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE D (1:2) TO X
           DISPLAY "OK".
           STOP RUN.
