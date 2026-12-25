      *>--- conformance-case
      *> id: procedure-header-second-raising-name-other-class
      *> rules: [2002-SR-14.1.2-7, SR-14.2.2-7, 2014-SR-14.2.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14-pd-raising-name-legal
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR7: "Exception-name-1 shall be a level-3
      *> exception-name for EC-USER." (§2014:14.2.2 and §2002:14.1.2
      *> likewise.) EC-USER-ONE is one. EC-SIZE-OVERFLOW, the second
      *> name of the phrase, is level-3, but it is not under EC-USER.
      *> Fails if only the first name of the RAISING phrase is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503EM.
       PROCEDURE DIVISION.
           DISPLAY "RAISING EXCEPTION-NAME"
           GOBACK.
       END PROGRAM M503EM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503ES.
<<     PROCEDURE DIVISION RAISING EC-USER-ONE EC-SIZE-OVERFLOW.
           GOBACK.
       END PROGRAM M503ES.
