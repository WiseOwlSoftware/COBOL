      *>--- conformance-case
      *> id: g2002-gr-11-6-3-3-final-method-overridden-control
      *> rules: [2002-GR-11.6.3-3, 2014-GR-11.7.3-3, 2014-GR-11.7-p1,
      *>    GR-11.7.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-gr-11-6-3-3-final-method-overridden: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MFCK INHERITS FROM BASE.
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
           DISPLAY "C-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS G2MFCK.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MFDK INHERITS FROM G2MFCK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MFCK.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1 OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "D-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS G2MFDK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MFCMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM G2MFCMK.
