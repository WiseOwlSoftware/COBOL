      *>--- conformance-case
      *> id: factory-implements-a-class
      *> rules: [2002-SR-11.3.2-1, 2014-SR-11.4.2-1, SR-11.4.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: factory-implements-a-class-control
      *> source-format: fixed
      *>---
      *> §2023:11.4.3 SR1 (§2014:11.4.2 SR1, §2002:11.3.2 SR1):
      *> "Interface-name-1 shall be the name of an interface specified
      *> in the REPOSITORY paragraph of the containing class
      *> definition." FICK is in the REPOSITORY paragraph of the class,
      *> but it is a class. Fails if the name is looked up there
      *> whatever it names. In the control FICKK is an interface.
       IDENTIFICATION DIVISION.
       CLASS-ID. FICK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS FICK.
       IDENTIFICATION DIVISION.
       CLASS-ID. FICC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS FICK.
       IDENTIFICATION DIVISION.
<<     FACTORY. IMPLEMENTS FICK.
       END FACTORY.
       END CLASS FICC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FICM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM FICM.
