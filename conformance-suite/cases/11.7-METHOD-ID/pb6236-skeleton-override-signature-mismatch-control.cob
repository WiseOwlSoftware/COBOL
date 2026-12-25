      *>--- conformance-case
      *> id: pb6236-skeleton-override-signature-mismatch-control
      *> rules: [SR-11.7.3-9, 2014-SR-11.7.2-9, 2002-SR-11.6.2-9]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of pb6236-skeleton-override-signature-mismatch:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6236BMK.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6236BMK.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6236BBK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           DISPLAY "V".
       END METHOD PUT.
       END OBJECT.
       END CLASS P6236BBK.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6236BSK INHERITS FROM P6236BBK USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6236BBK
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PUT OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           DISPLAY "V".
       END METHOD PUT.
       END OBJECT.
       END CLASS P6236BSK.
