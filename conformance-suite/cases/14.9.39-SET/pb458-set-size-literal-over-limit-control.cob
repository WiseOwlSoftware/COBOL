      *>--- conformance-case
      *> id: pb458-set-size-literal-over-limit-control
      *> rules: [SR-14.9.39.3-34]
      *> accept: {from: 2023}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> Control of pb458-set-size-literal-over-limit: integer-2 is not
      *> greater than the maximum size of data-name-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB458N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT IS 8.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO D
           SET SIZE OF D TO 8
           DISPLAY "DONE"
           STOP RUN.
