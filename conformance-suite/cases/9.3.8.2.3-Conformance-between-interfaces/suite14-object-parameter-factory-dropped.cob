      *>--- conformance-case
      *> id: suite14-object-parameter-factory-dropped
      *> rules: [GR-9.3.8.2.3-2, 2014-GR-9.3.8.1.2-2,
      *>    2002-GR-9.3.7.1.2-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: suite14_object_parameters_same_description
      *> source-format: fixed
      *>---
      *> §2014:9.3.8.1.2 GR2c: "the presence or absence of the FACTORY
      *> and ONLY phrases is the same in both interfaces."
      *> Only the interface writes FACTORY.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1ML1P9BA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE W1ML1P9BA.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1ML1P9BX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1ML1P9BA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1ML1P9BA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS W1ML1P9BX.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1ML1P9BI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1ML1P9BX.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE FACTORY OF W1ML1P9BX.
       PROCEDURE DIVISION USING L1.
       END METHOD M1.
       END INTERFACE W1ML1P9BI.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1ML1P9BK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1ML1P9BI
           CLASS W1ML1P9BX.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1ML1P9BI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE W1ML1P9BX.
       PROCEDURE DIVISION USING L1.
           DISPLAY "M1".
       END METHOD M1.
       END OBJECT.
       END CLASS W1ML1P9BK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1ML1P9B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1ML1P9BK
           INTERFACE W1ML1P9BI
           CLASS W1ML1P9BX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1ML1P9BK.
       01 R USAGE OBJECT REFERENCE W1ML1P9BI.
       01 S USAGE OBJECT REFERENCE W1ML1P9BI.
       01 V1 USAGE OBJECT REFERENCE FACTORY OF W1ML1P9BX.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1ML1P9BK "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" USING V1
           STOP RUN.
       END PROGRAM W1ML1P9B.
