      *>--- conformance-case
      *> id: strong14-pd-raising-name-legal
      *> rules: [SR-14.2.2-7, 2014-SR-14.2.2-7, 2002-SR-14.1.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR7: "Exception-name-1 shall be a level-3
      *> exception-name for EC-USER." (§2014:14.2.2 SR7, §2002:14.1.2
      *> SR7 likewise.) EC-USER-ONE is one. The control of the flagged
      *> tests. Fails if a level-3 EC-USER name is refused in the
      *> header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14REM.
       PROCEDURE DIVISION.
           DISPLAY "RAISING EXCEPTION-NAME"
           GOBACK.
       END PROGRAM S14REM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RES.
       PROCEDURE DIVISION RAISING EC-USER-ONE.
           GOBACK.
       END PROGRAM S14RES.
