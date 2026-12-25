      *>--- conformance-case
      *> id: g2002-expanded-interface-interface-not-in-repository-control
      *> rules: [SR-12.3.8.3-7, 2014-SR-12.3.7.2-7, 2002-SR-12.2.7.2-7]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of g2002-expanded-interface-interface-not-in-repository:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. REIIABK.
       END INTERFACE REIIABK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. REIIPBK USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE T.
       END INTERFACE REIIPBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REIIMNBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE REIIPBK
           INTERFACE REIIABK
           INTERFACE REX EXPANDS REIIPBK USING REIIABK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM REIIMNBK.
