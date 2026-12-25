      *>--- conformance-case
      *> id: g2mid03-override-final-method-control
      *> rules: [2002-SR-11.6.2-3, SR-11.7.3-3, 2014-SR-11.7.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2mid03-override-final-method: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDFK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "F-M".
       END METHOD M.
       END OBJECT.
       END CLASS G2MIDFK.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDGK INHERITS FROM G2MIDFK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MIDFK.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "G-M".
       END METHOD M.
       END OBJECT.
       END CLASS G2MIDGK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MIDFMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM G2MIDFMK.
