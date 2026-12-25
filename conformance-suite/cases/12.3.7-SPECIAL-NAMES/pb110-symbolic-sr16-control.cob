      *>--- conformance-case
      *> id: pb110-symbolic-sr16-control
      *> rules: [SR-12.3.7.3-16, 2014-SR-12.3.6.2-16,
      *>    2002-SR-12.2.6.2-16]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb110-symbolic-sr16: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB110S16K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS S3 S4 ARE 7 8.
       PROCEDURE DIVISION.
           STOP RUN.
