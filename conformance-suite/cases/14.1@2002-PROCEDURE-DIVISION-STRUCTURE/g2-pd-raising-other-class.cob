      *>--- conformance-case
      *> id: g2-pd-raising-other-class
      *> rules: [2002-SR-14.1.2-7, SR-14.2.2-7, 2014-SR-14.2.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14-pd-raising-name-legal
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR7: "Exception-name-1 shall be a level-3
      *> exception-name for EC-USER." (§2014:14.2.2 and §2002:14.1.2
      *> likewise.) EC-SIZE-OVERFLOW is level-3, but it is not under
      *> EC-USER. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14REM.
       PROCEDURE DIVISION.
           DISPLAY "RAISING EXCEPTION-NAME"
           GOBACK.
       END PROGRAM S14REM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RES.
<<     PROCEDURE DIVISION RAISING EC-SIZE-OVERFLOW.
           GOBACK.
       END PROGRAM S14RES.
