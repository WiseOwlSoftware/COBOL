      *>--- conformance-case
      *> id: expanded-class-second-parameter-missing-control
      *> rules: [SR-12.3.8.3-4, 2014-SR-12.3.7.2-4,
      *>    2002-SR-12.2.7.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of
      *> expanded-class-second-parameter-missing:
      *> both actual parameters are defined in the paragraph.
       IDENTIFICATION DIVISION.
       CLASS-ID. XCITCK.
       END CLASS XCITCK.
       IDENTIFICATION DIVISION.
       CLASS-ID. XCITDK.
       END CLASS XCITDK.
       IDENTIFICATION DIVISION.
       CLASS-ID. XCBOXK USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS U.
       END CLASS XCBOXK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XCMAINK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS XCITCK
           CLASS XCITDK
           CLASS XCBOXK
           CLASS REX EXPANDS XCBOXK USING XCITCK XCITDK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM XCMAINK.
