      *>--- conformance-case
      *> id: pb9231-justified-alphanumeric-edited-85-ok
      *> rules: [1985-SR-VI.5.6.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.6.3 SR3: "The JUSTIFIED clause cannot be
      *> specified for any data item described as numeric or for
      *> which editing is specified." The program without the
      *> violation: XXX describes an alphanumeric item, whose data
      *> the clause aligns at the right.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9231J3K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC XXX JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "X" TO A.
           DISPLAY "[" A "]".
           STOP RUN.
