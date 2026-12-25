      *>--- conformance-case
      *> id: inspect-two-before-phrases
      *> rules: [1985-SR-VI.6.18.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: inspect-two-before-phrases-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPTWOB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(6) VALUE "ABABAB".
       01 C1 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT Y TALLYING C1 FOR ALL "A" BEFORE "B" BEFORE "X".
           DISPLAY "OK".
           STOP RUN.
