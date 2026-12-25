      *>--- conformance-case
      *> id: c13n2-any-length-function-returning-ok
      *> rules: [SR-13.18.2.3-4, 2014-SR-13.18.2.2-4,
      *>    2002-SR-13.16.2.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13n2-any-length-function-returning: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. C13N2AFK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X.
       01 L-R PIC X.
       PROCEDURE DIVISION USING L RETURNING L-R.
       F-MAIN.
           MOVE L TO L-R
           GOBACK.
       END FUNCTION C13N2AFK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13N2AMK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION C13N2AFK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       01 B PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION C13N2AFK(A) TO B
           DISPLAY B
           STOP RUN.
       END PROGRAM C13N2AMK.
