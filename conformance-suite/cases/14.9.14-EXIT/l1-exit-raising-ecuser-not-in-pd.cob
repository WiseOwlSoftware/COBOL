      *>--- conformance-case
      *> id: l1-exit-raising-ecuser-not-in-pd
      *> rules: [2002-SR-14.8.13.2-3, 2014-SR-14.9.13.2-3,
      *>    SR-14.9.14.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: l1-exit-raising-ecuser-not-in-pd-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR3 (§2014:14.9.13.2 SR3, §2002:14.8.13.2 SR3):
      *> "If exception-name-1 is a level-3 exception-name for EC-USER,
      *> exception-name-1 shall be specified in the RAISING phrase of
      *> the procedure division header". This header has no RAISING
      *> phrase. The control's has one. Fails if the marked line is
      *> accepted in silence. The statement is written over several
      *> lines so that the marked line holds the operand alone: the
      *> archaic EXIT PROGRAM of 2023 stands on another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGL1XR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING EXCEPTION
<<                 EC-USER-L1NOPD
           END-IF.
           DISPLAY "OK".
           STOP RUN.
