      *>--- conformance-case
      *> id: set-size-literal-negative
      *> rules: [SR-14.9.39.3-34]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: set-size-literal-negative-control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR34. Integer-2 of the marked SET statement is
      *> negative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETSZN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT IS 8.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO D
<<         SET SIZE OF D TO -1
           DISPLAY "DONE"
           STOP RUN.
