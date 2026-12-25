      *>--- conformance-case
      *> id: g2002-expanded-class-interface-not-in-repository-control
      *> rules: [SR-12.3.8.3-4, 2014-SR-12.3.7.2-4, 2002-SR-12.2.7.2-4,
      *>    2002-FMT-12.2.7.1, 2014-FMT-12.3.7.1]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of g2002-expanded-class-interface-not-in-repository:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. RECIABK.
       END INTERFACE RECIABK.
       IDENTIFICATION DIVISION.
       CLASS-ID. RECIPBK USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE T.
       END CLASS RECIPBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECIMNBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RECIPBK
           INTERFACE RECIABK
           CLASS REX EXPANDS RECIPBK USING RECIABK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RECIMNBK.
