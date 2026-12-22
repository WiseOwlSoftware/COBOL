      *>--- conformance-case
      *> id: class_without_base_not_a_base_interface
      *> rules: [GR-16.2-p1]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:16.2 p1 (GR-16.2-p1): "The following is
      *> the specification of the formal interfaces that are supported
      *> by the standard BASE class. The interface BaseFactoryInterface
      *> specifies the factory interface of the BASE class, and the
      *> interface BaseInterface specifies the object interface of the
      *> BASE class."
      *> The one violation: an object of a class that does not inherit
      *> BASE is set to a BaseInterface reference.
       IDENTIFICATION DIVISION.
       CLASS-ID. PLAIN.
       END CLASS PLAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PLAIN
           INTERFACE BaseInterface.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I USAGE OBJECT REFERENCE BaseInterface.
       01 P USAGE OBJECT REFERENCE PLAIN.
       PROCEDURE DIVISION.
           SET I TO P
           STOP RUN.
       END PROGRAM NEGM.
