      *>--- conformance-case
      *> id: g2ios03-io-section-in-class-outer-control
      *> rules: [2002-SR-12.3.2-1, 2014-SR-12.4.2-1, SR-12.4.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2ios03-io-section-in-class-outer:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2IOSCK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RUNO.
       PROCEDURE DIVISION.
       MAIN-M.
           CONTINUE.
       END METHOD RUNO.
       END OBJECT.
       END CLASS G2IOSCK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2IOSCMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM G2IOSCMK.
