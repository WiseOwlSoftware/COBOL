      *>--- conformance-case
      *> id: suite14-object-parameter-only-added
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
      *> Only the class writes ONLY.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WCSG84FA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE WCSG84FA.
       IDENTIFICATION DIVISION.
       CLASS-ID. WCSG84FX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WCSG84FA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WCSG84FA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS WCSG84FX.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WCSG84FI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WCSG84FX.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE WCSG84FX.
       PROCEDURE DIVISION USING L1.
       END METHOD M1.
       END INTERFACE WCSG84FI.
       IDENTIFICATION DIVISION.
       CLASS-ID. WCSG84FK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WCSG84FI
           CLASS WCSG84FX.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WCSG84FI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE WCSG84FX ONLY.
       PROCEDURE DIVISION USING L1.
           DISPLAY "M1".
       END METHOD M1.
       END OBJECT.
       END CLASS WCSG84FK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCSG84F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WCSG84FK
           INTERFACE WCSG84FI
           CLASS WCSG84FX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WCSG84FK.
       01 R USAGE OBJECT REFERENCE WCSG84FI.
       01 S USAGE OBJECT REFERENCE WCSG84FI.
       01 V1 USAGE OBJECT REFERENCE WCSG84FX.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WCSG84FK "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" USING V1
           STOP RUN.
       END PROGRAM WCSG84F.
