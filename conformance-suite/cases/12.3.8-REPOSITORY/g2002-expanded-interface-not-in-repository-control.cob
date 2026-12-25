      *>--- conformance-case
      *> id: g2002-expanded-interface-not-in-repository-control
      *> rules: [SR-12.3.8.3-7, 2014-SR-12.3.7.2-7, 2002-SR-12.2.7.2-7]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of g2002-expanded-interface-not-in-repository:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. REICABK.
       END CLASS REICABK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. REICPBK USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END INTERFACE REICPBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REICMNBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS REICABK
           INTERFACE REICPBK
           INTERFACE REX EXPANDS REICPBK USING REICABK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM REICMNBK.
