      *>--- conformance-case
      *> id: exit-raising-ecuser-other-name-listed
      *> rules: [2002-SR-14.8.13.2-3, 2014-SR-14.9.13.2-3,
      *>    SR-14.9.14.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: exit-raising-ecuser-other-name-listed-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR3 (§2014:14.9.13.2 SR3, §2002:14.8.13.2
      *> SR3): "If exception-name-1 is a level-3 exception-name for
      *> EC-USER, exception-name-1 shall be specified in the RAISING
      *> phrase of the procedure division header".
      *> The header has a RAISING phrase, but with another EC-USER
      *> name. The marked line holds the operand alone: the archaic
      *> EXIT PROGRAM of 2023 stands on another line. Fails if a
      *> compiler asks only for a RAISING phrase and does not compare
      *> the name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310XR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "N".
       PROCEDURE DIVISION RAISING EC-USER-M1310ONE.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING EXCEPTION
<<                 EC-USER-M1310TWO
           END-IF.
           DISPLAY "OK".
           STOP RUN.
