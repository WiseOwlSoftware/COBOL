      *>--- conformance-case
      *> id: pb452-set-content-not-standard-float-control
      *> rules: [SR-14.9.39.3-32, GR-14.9.39.4-33,
      *>    2014-SR-14.9.35.2-32]
      *> accept: {from: 2014}
      *> requires: [A.3-17]
      *> source-format: fixed
      *>---
      *> Control of pb452-set-content-not-standard-float: identifier-14
      *> is described with a standard floating-point usage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB452NOTSTANDARDFLOAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LONG USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET CONTENT OF WS-LONG TO FLOAT-INFINITY
           DISPLAY "DONE"
           STOP RUN.
