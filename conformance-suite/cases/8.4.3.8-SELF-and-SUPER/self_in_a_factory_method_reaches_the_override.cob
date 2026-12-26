      *>--- conformance-case
      *> id: self_in_a_factory_method_reaches_the_override
      *> rules: [GR-8.4.3.8.4-2, 2014-GR-8.4.2.8.3-2,
      *>    2002-GR-8.4.2.8.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.8.4 GR2: "If SELF is specified for a method
      *> invocation, the method resolution is based upon the set of
      *> methods defined for the runtime class of the object
      *> referenced by SELF." WHOAMI is a factory method of M109FA.
      *> Invoked on the factory object of M109FB, which inherits
      *> it, SELF is that object and SHOWNAME is the method of
      *> M109FB; on the factory object of M109FA it is the one of
      *> M109FA. Fails if SELF in a factory method is bound to the
      *> class that contains the invocation.
       IDENTIFICATION DIVISION.
       CLASS-ID. M109FA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHOAMI.
       PROCEDURE DIVISION.
           INVOKE SELF "SHOWNAME".
       END METHOD WHOAMI.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWNAME.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY OF THE SUPERCLASS".
       END METHOD SHOWNAME.
       END FACTORY.
       END CLASS M109FA.
       IDENTIFICATION DIVISION.
       CLASS-ID. M109FB INHERITS FROM M109FA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M109FA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWNAME OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY OF THE SUBCLASS".
       END METHOD SHOWNAME.
       END FACTORY.
       END CLASS M109FB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109FM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS M109FA
           CLASS M109FB.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE M109FB "WHOAMI"
           INVOKE M109FA "WHOAMI"
           STOP RUN.
       END PROGRAM M109FM.
