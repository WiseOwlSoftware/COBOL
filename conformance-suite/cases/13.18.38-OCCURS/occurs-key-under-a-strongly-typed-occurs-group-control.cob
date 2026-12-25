      *>--- conformance-case
      *> id: occurs-key-under-a-strongly-typed-occurs-group-control
      *> rules: [2002-SR-13.16.36.2-4, 2014-SR-13.18.38.2-4,
      *>    SR-13.18.38.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of occurs-key-under-a-strongly-typed-occurs-group:
      *> the same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCKSTRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 K PIC X.
       01  RT TYPEDEF STRONG.
           05 T OCCURS 3 ASCENDING K. 10 G TYPE ST.
       01  R TYPE RT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
