      *>--- conformance-case
      *> id: g2ios02-io-section-in-method-control
      *> rules: [2002-SR-12.3.2-1, 2014-SR-12.4.2-1, SR-12.4.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2ios02-io-section-in-method:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2IOSMK INHERITS FROM BASE.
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
       END CLASS G2IOSMK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2IOSMMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM G2IOSMMK.
