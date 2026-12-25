      *>--- conformance-case
      *> id: g2mid32-set-property-using-and-returning-control
      *> rules: [2002-SR-11.6.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of g2mid32-set-property-using-and-returning:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2M32CK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SET PROPERTY PV.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC 9.
       PROCEDURE DIVISION USING LK-A.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS G2M32CK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2M32MK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM G2M32MK.
