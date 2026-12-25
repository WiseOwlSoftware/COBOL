      *>--- conformance-case
      *> id: g2002-repository-program-names-nothing-control
      *> rules: [SR-12.3.8.3-14, 2014-SR-12.3.7.2-14,
      *>    2002-SR-12.2.7.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-repository-program-names-nothing:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNPUBK.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM RNPUBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNPMNBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM RNPUBK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RNPMNBK.
