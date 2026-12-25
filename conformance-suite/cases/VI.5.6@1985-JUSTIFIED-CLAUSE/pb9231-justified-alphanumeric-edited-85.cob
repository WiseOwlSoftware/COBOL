      *>--- conformance-case
      *> id: pb9231-justified-alphanumeric-edited-85
      *> rules: [1985-SR-VI.5.6.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb9231-justified-alphanumeric-edited-85-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.5.6.3 SR3: "The JUSTIFIED clause cannot be
      *> specified for any data item described as numeric or for
      *> which editing is specified." XBX describes an alphanumeric
      *> edited item: editing is specified for it.
      *> Fails if the compiler takes only a numeric edited item for
      *> one with editing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9231J3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC XBX JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
