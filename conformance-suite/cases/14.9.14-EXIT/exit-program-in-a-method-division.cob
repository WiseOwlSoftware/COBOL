      *>--- conformance-case
      *> id: exit-program-in-a-method-division
      *> rules: [2002-SR-14.8.13.2-7, 2014-SR-14.9.13.2-7,
      *>    SR-14.9.14.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: exit-program-in-a-method-division-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR7 (§2014:14.9.13.2 SR7, §2002:14.8.13.2 SR7):
      *> an EXIT PROGRAM statement may be specified only in a program
      *> procedure division. This one stands in a method. The control
      *> holds it in a program. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPGMN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM EXPGMN.
       IDENTIFICATION DIVISION.
       CLASS-ID. EXPGMC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. EXPGMM.
       PROCEDURE DIVISION.
       M-MAIN.
<<         EXIT PROGRAM.
       END METHOD EXPGMM.
       END OBJECT.
       END CLASS EXPGMC.
