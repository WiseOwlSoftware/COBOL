      *>--- conformance-case
      *> id: inspect-two-before-phrases-control
      *> rules: [1985-SR-VI.6.18.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> inspect-two-before-phrases:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPTWOB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(6) VALUE "ABABAB".
       01 C1 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT Y TALLYING C1 FOR ALL "A" BEFORE "B".
           DISPLAY "OK".
           STOP RUN.
