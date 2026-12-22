      *>--- conformance-case
      *> id: object_to_interface_conformance_reverse_refused
      *> rules: [GR-9.3.8.2.1-p1]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:9.3.8.2.1 p1 (GR-9.3.8.2.1-p1):
      *> "Conformance for objects allows an object to be used according
      *> to an interface other than the interface of its own class.
      *> Conformance is a unidirectional relation from one interface to
      *> another interface and from an object to an interface."
      *> The one violation is SET Y TO I: an interface-described sender
      *> into an object-class receiver. The relation runs one way, so it
      *> is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12CR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12X
           CLASS S12Y
           INTERFACE S12IF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE S12X.
       01 Y USAGE OBJECT REFERENCE S12Y.
       01 I USAGE OBJECT REFERENCE S12IF.
       PROCEDURE DIVISION.
           INVOKE S12X "NEW" RETURNING X.
           INVOKE S12Y "NEW" RETURNING Y.
           SET I TO X.
           INVOKE I "HI".
           SET I TO Y.
           INVOKE I "HI".
           SET Y TO I.
           STOP RUN.
       END PROGRAM S12CR.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S12IF.
       PROCEDURE DIVISION.
       METHOD-ID. HI.
       PROCEDURE DIVISION.
       END METHOD HI.
       END INTERFACE S12IF.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12X INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE S12IF.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS S12IF.
       PROCEDURE DIVISION.
       METHOD-ID. HI.
       PROCEDURE DIVISION.
           DISPLAY "X".
       END METHOD HI.
       END OBJECT.
       END CLASS S12X.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12Y INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE S12IF.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS S12IF.
       PROCEDURE DIVISION.
       METHOD-ID. HI.
       PROCEDURE DIVISION.
           DISPLAY "Y".
       END METHOD HI.
       END OBJECT.
       END CLASS S12Y.
