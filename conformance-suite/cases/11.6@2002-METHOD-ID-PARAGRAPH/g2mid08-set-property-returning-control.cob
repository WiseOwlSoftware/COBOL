      *>--- conformance-case
      *> id: g2mid08-set-property-returning-control
      *> rules: [2002-SR-11.6.2-7, 2014-SR-11.7.2-7, SR-11.7.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2mid08-set-property-returning:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDRK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY PX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC X.
       01  LK-R PIC X.
       PROCEDURE DIVISION USING LK-A.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS G2MIDRK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MIDRMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM G2MIDRMK.
