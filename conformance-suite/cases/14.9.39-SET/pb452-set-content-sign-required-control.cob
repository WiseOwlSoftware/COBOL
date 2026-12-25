      *>--- conformance-case
      *> id: pb452-set-content-sign-required-control
      *> rules: [GR-14.9.39.4-32, 2014-SR-14.9.35.2-31]
      *> accept: {from: 2014}
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> Control of pb452-set-content-sign-required: the SIGN phrase is
      *> specified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB452SIGNREQUIRED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-BINARY USAGE BINARY-SHORT SIGNED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET CONTENT OF WS-BINARY TO FARTHEST-FROM-ZERO SIGN POSITIVE
           DISPLAY "DONE"
           STOP RUN.
