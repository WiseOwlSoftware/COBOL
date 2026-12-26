      *>--- conformance-case
      *> id: property-name-of-the-second-superclass
      *> rules: [SR-13.18.42.3-4, 2014-SR-13.18.42.2-4,
      *>    2002-SR-13.16.40.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: property-name-of-the-second-superclass-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.3 SR4 (§2014:13.18.42.2 SR4, §2002:13.16.40.2
      *> SR4): "The data-name for the subject of the entry shall not be
      *> the same as a property-name defined in a superclass." P2SC
      *> inherits directly from P2SA and P2SB, in that order, and N is a
      *> property-name of P2SB. Fails if only the first class of the
      *> INHERITS phrase is searched.
       IDENTIFICATION DIVISION.
       CLASS-ID. P2SA INHERITS FROM BASE.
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
       END CLASS P2SA.
       IDENTIFICATION DIVISION.
       CLASS-ID. P2SB INHERITS FROM BASE.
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
       END CLASS P2SB.
       IDENTIFICATION DIVISION.
       CLASS-ID. P2SC INHERITS FROM P2SA P2SB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P2SA
           CLASS P2SB.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 N PIC 9 VALUE 2 PROPERTY.
       END OBJECT.
       END CLASS P2SC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2SM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM P2SM.
