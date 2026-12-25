      *>--- conformance-case
      *> id: expanded-interface-second-parameter-missing-control
      *> rules: [SR-12.3.8.3-7, 2014-SR-12.3.7.2-7,
      *>    2002-SR-12.2.7.2-7]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of
      *> expanded-interface-second-parameter-missing:
      *> both actual parameters are defined in the paragraph.
       IDENTIFICATION DIVISION.
       CLASS-ID. XIITCK.
       END CLASS XIITCK.
       IDENTIFICATION DIVISION.
       CLASS-ID. XIITDK.
       END CLASS XIITDK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. XIBOXK USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS U.
       END INTERFACE XIBOXK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIMAINK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS XIITCK
           CLASS XIITDK
           INTERFACE XIBOXK
           INTERFACE REX EXPANDS XIBOXK USING XIITCK XIITDK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM XIMAINK.
