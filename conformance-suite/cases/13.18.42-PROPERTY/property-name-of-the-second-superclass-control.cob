      *>--- conformance-case
      *> id: property-name-of-the-second-superclass-control
      *> rules: [SR-13.18.42.3-4, 2014-SR-13.18.42.2-4,
      *>    2002-SR-13.16.40.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of
      *> property-name-of-the-second-superclass:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. P2KA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 3 PROPERTY.
       END OBJECT.
       END CLASS P2KA.
       IDENTIFICATION DIVISION.
       CLASS-ID. P2KB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1 PROPERTY.
       END OBJECT.
       END CLASS P2KB.
       IDENTIFICATION DIVISION.
       CLASS-ID. P2KC INHERITS FROM P2KA P2KB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P2KA
           CLASS P2KB.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC 9 VALUE 2 PROPERTY.
       END OBJECT.
       END CLASS P2KC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2KM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM P2KM.
