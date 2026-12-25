      *>--- conformance-case
      *> id: l1-exit-raising-level2-name
      *> rules: [2002-SR-14.8.13.2-3, 2014-SR-14.9.13.2-3,
      *>    SR-14.9.14.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: l1-exit-raising-level2-name-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR3 (§2014:14.9.13.2 SR3, §2002:14.8.13.2 SR3):
      *> "Exception-name-1 shall be a level-3 exception-name". EC-BOUND
      *> is level-2. The control names the level-3 EC-BOUND-SUBSCRIPT.
      *> Fails if the marked line is accepted in silence. The statement
      *> is written over several lines so that the marked line holds the
      *> operand alone: the archaic EXIT PROGRAM of 2023 stands on
      *> another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGL1XR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING EXCEPTION
<<                 EC-BOUND
           END-IF.
           DISPLAY "OK".
           STOP RUN.
