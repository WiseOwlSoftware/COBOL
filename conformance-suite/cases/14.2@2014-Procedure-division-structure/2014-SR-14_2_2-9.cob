      *>--- conformance-case
      *> id: 2014-SR-14_2_2-9
      *> rules: [2014-SR-14.2.2-9, SR-14.2.2-9, 2002-SR-14.1.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14-pd-raising-class-legal
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR9: "Interface-name-1 shall be the name of an
      *> interface specified in the REPOSITORY paragraph."
      *> (§2014:14.2.2 and §2002:14.1.2 likewise.) S14RIB is an
      *> interface that the REPOSITORY paragraph does not specify.
      *> 8.4.6.4, the scope of the name, forbids this text too, since
      *> only the containing definition may be named without a
      *> REPOSITORY entry. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RCM.
       PROCEDURE DIVISION.
           DISPLAY "RAISING CLASS-NAME"
           GOBACK.
       END PROGRAM S14RCM.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S14RIA.
       END INTERFACE S14RIA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S14RIB.
       END INTERFACE S14RIB.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14RCA.
       END CLASS S14RCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14RCB.
       END CLASS S14RCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14RCA
           INTERFACE S14RIA.
<<     PROCEDURE DIVISION RAISING S14RCA S14RIB.
           GOBACK.
       END PROGRAM S14RCS.
