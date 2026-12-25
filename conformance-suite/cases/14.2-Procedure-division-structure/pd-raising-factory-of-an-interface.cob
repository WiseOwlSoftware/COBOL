      *>--- conformance-case
      *> id: pd-raising-factory-of-an-interface
      *> rules: [SR-14.2.2-8, 2014-SR-14.2.2-8, 2002-SR-14.1.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pd-raising-with-sections-control
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR8 (§2014:14.2.2 SR8, §2002:14.1.2 SR8
      *> likewise): "Object-class-name-1 shall be the name of a class
      *> specified in the REPOSITORY paragraph." The name after FACTORY
      *> OF is object-class-name-1. PRFIA is specified there, as an
      *> interface. Fails if the name after FACTORY OF is looked up
      *> among the classes and the interfaces, as the name without
      *> FACTORY is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRFM.
       PROCEDURE DIVISION.
           DISPLAY "RAISING CLASS-NAME"
           GOBACK.
       END PROGRAM PRFM.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PRFIA.
       END INTERFACE PRFIA.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRFCA.
       END CLASS PRFCA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRFS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRFCA
           INTERFACE PRFIA.
<<     PROCEDURE DIVISION RAISING FACTORY OF PRFIA.
       S1 SECTION.
       P1.
           GOBACK.
       END PROGRAM PRFS.
