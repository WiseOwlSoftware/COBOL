      *>--- conformance-case
      *> id: g2002-source-computer-in-instance-control
      *> rules: [SR-12.3.3-3, 2014-SR-12.3.2-3, 2002-SR-12.2.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-source-computer-in-instance:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. CFGCLDK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       END OBJECT.
       END CLASS CFGCLDK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGMNDK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM CFGMNDK.
