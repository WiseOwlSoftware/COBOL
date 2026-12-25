      *>--- conformance-case
      *> id: factory-implements-second-not-in-class-repository
      *> rules: [2002-SR-11.3.2-1, 2014-SR-11.4.2-1, SR-11.4.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: factory-implements-second-not-in-class-repository-control
      *> source-format: fixed
      *>---
      *> §2023:11.4.3 SR1 (§2014:11.4.2 SR1, §2002:11.3.2 SR1):
      *> "Interface-name-1 shall be the name of an interface specified
      *> in the REPOSITORY paragraph of the containing class
      *> definition." The factory implements FISRA and FISRB and has
      *> both their methods, but the REPOSITORY paragraph of the class
      *> specifies FISRA only. Fails if only the first name of the list
      *> is looked up.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FISRA.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
       END METHOD MA.
       END INTERFACE FISRA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FISRB.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
       END METHOD MB.
       END INTERFACE FISRB.
       IDENTIFICATION DIVISION.
       CLASS-ID. FISRC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE FISRA.
       IDENTIFICATION DIVISION.
<<     FACTORY. IMPLEMENTS FISRA FISRB.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "MA".
       END METHOD MA.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
           DISPLAY "MB".
       END METHOD MB.
       END FACTORY.
       END CLASS FISRC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FISRM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM FISRM.
