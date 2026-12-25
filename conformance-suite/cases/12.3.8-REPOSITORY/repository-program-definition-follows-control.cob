      *>--- conformance-case
      *> id: repository-program-definition-follows-control
      *> rules: [SR-12.3.8.3-14, 2014-SR-12.3.7.2-14,
      *>    2002-SR-12.2.7.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of repository-program-definition-follows: the
      *> definition of the program precedes the paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPDFLTK.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM RPDFLTK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPDFMNK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM RPDFLTK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RPDFMNK.
