      *>--- conformance-case
      *> id: object-implements-second-not-in-class-repository
      *> rules: [2002-SR-11.7.2-1, 2014-SR-11.8.2-1, SR-11.8.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: object-implements-second-not-in-class-repository-control
      *> source-format: fixed
      *>---
      *> §2023:11.8.3 SR1 (§2014:11.8.2 SR1, §2002:11.7.2 SR1):
      *> "Interface-name-1 shall be the name of an interface specified
      *> in the REPOSITORY paragraph of the containing class
      *> definition." The object implements OISRA and OISRB and has
      *> both their methods, but the REPOSITORY paragraph of the class
      *> specifies OISRA only. Fails if only the first name of the list
      *> is looked up.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. OISRA.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
       END METHOD MA.
       END INTERFACE OISRA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. OISRB.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
       END METHOD MB.
       END INTERFACE OISRB.
       IDENTIFICATION DIVISION.
       CLASS-ID. OISRC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE OISRA.
       IDENTIFICATION DIVISION.
<<     OBJECT. IMPLEMENTS OISRA OISRB.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "MA".
       END METHOD MA.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
           DISPLAY "MB".
       END METHOD MB.
       END OBJECT.
       END CLASS OISRC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OISRM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM OISRM.
