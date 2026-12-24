      *>--- conformance-case
      *> id: g2mid30-get-property-no-returning-control
      *> rules: [2002-SR-11.6.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of g2mid30-get-property-no-returning:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2M30CK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-V PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY PV.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-R PIC 9.
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE W-V TO LK-R.
       END METHOD.
       END OBJECT.
       END CLASS G2M30CK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2M30MK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM G2M30MK.
