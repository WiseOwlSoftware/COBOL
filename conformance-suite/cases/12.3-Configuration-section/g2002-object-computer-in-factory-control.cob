      *>--- conformance-case
      *> id: g2002-object-computer-in-factory-control
      *> rules: [SR-12.3.3-3, 2014-SR-12.3.2-3, 2002-SR-12.2.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-object-computer-in-factory:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. CFGCLBK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       END FACTORY.
       END CLASS CFGCLBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGMNBK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM CFGMNBK.
