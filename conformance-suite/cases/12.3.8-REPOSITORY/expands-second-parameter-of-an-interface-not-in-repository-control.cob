      *>--- conformance-case
      *> id: expands-second-parameter-of-an-interface-not-in-repository-control
      *> rules: [SR-12.3.8.3-7, 2014-SR-12.3.7.2-7, 2002-SR-12.2.7.2-7]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of expands-second-parameter-of-an-interface-not-in-repository:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. XSPIAK.
       END CLASS XSPIAK.
       IDENTIFICATION DIVISION.
       CLASS-ID. XSPIBK.
       END CLASS XSPIBK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. XSPIPK USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS U.
       END INTERFACE XSPIPK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XSPIMK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE XSPIPK
           CLASS XSPIAK
           CLASS XSPIBK
           INTERFACE XPD EXPANDS XSPIPK USING XSPIAK XSPIBK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM XSPIMK.
