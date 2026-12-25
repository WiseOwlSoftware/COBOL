      *>--- conformance-case
      *> id: g2002-gr-11-2-3-3-final-class-as-superclass-control
      *> rules: [2002-GR-11.2.3-3, 2014-SR-11.3.2-5, 2014-GR-11.3.3-3,
      *>    2014-GR-11.3-p1, 2002-SR-11.2.2-5, SR-11.3.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-gr-11-2-3-3-final-class-as-superclass:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CLFXK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "FX-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS G2CLFXK.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CLSBK INHERITS FROM G2CLFXK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2CLFXK.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M2.
       PROCEDURE DIVISION.
           DISPLAY "SB-M2".
       END METHOD M2.
       END OBJECT.
       END CLASS G2CLSBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CLMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM G2CLMK.
