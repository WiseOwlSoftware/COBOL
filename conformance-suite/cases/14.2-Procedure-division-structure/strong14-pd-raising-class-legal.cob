      *>--- conformance-case
      *> id: strong14-pd-raising-class-legal
      *> rules: [SR-14.2.2-8, SR-14.2.2-9, 2014-SR-14.2.2-8,
      *>    2014-SR-14.2.2-9, 2002-SR-14.1.2-8, 2002-SR-14.1.2-9,
      *>    FMT-14.2.1, 2014-FMT-14.2.1, 2002-FMT-14.1.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR8: "Object-class-name-1 shall be the name of a
      *> class specified in the REPOSITORY paragraph." SR9:
      *> "Interface-name-1 shall be the name of an interface specified
      *> in the REPOSITORY paragraph." (§2014:14.2.2 and §2002:14.1.2
      *> likewise.) The header names a class and an interface that the
      *> REPOSITORY paragraph specifies. The class S14RCB and the
      *> interface S14RIB are defined in the group and are not
      *> specified. The control of the flagged tests. Fails if the
      *> header is refused.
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
       PROCEDURE DIVISION RAISING S14RCA S14RIA.
           GOBACK.
       END PROGRAM S14RCS.
