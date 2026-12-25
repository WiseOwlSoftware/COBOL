      *>--- conformance-case
      *> id: set-size-literal-negative-control
      *> rules: [SR-14.9.39.3-34]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> requires: [A.4.5]
      *>---
      *> Control of set-size-literal-negative: integer-2 is zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSZN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT IS 8.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO D
           SET SIZE OF D TO 0
           DISPLAY "DONE"
           STOP RUN.
