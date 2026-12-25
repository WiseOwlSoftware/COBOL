      *>--- conformance-case
      *> id: g2002-expanded-class-not-in-repository-control
      *> rules: [SR-12.3.8.3-4, 2014-SR-12.3.7.2-4, 2002-SR-12.2.7.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of g2002-expanded-class-not-in-repository:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. RECCABK.
       END CLASS RECCABK.
       IDENTIFICATION DIVISION.
       CLASS-ID. RECCPBK USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END CLASS RECCPBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECCMNBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RECCABK
           CLASS RECCPBK
           CLASS REX EXPANDS RECCPBK USING RECCABK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RECCMNBK.
