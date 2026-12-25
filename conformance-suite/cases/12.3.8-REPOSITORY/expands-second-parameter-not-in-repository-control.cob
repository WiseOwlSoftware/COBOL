      *>--- conformance-case
      *> id: expands-second-parameter-not-in-repository-control
      *> rules: [SR-12.3.8.3-4, 2014-SR-12.3.7.2-4, 2002-SR-12.2.7.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of expands-second-parameter-not-in-repository:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. XSPCAK.
       END CLASS XSPCAK.
       IDENTIFICATION DIVISION.
       CLASS-ID. XSPCBK.
       END CLASS XSPCBK.
       IDENTIFICATION DIVISION.
       CLASS-ID. XSPCPK USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS U.
       END CLASS XSPCPK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XSPCMK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS XSPCPK
           CLASS XSPCAK
           CLASS XSPCBK
           CLASS XPD EXPANDS XSPCPK USING XSPCAK XSPCBK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM XSPCMK.
