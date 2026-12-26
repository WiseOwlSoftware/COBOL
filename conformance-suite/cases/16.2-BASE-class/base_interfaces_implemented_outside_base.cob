      *>--- conformance-case
      *> id: base_interfaces_implemented_outside_base
      *> rules: [GR-16.2-p1, 2002-GR-16.1-p1, 2014-GR-16.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:16.2 p1 (GR-16.2-p1): "The following is
      *> the specification of the formal interfaces that are supported
      *> by the standard BASE class. The interface BaseFactoryInterface
      *> specifies the factory interface of the BASE class, and the
      *> interface BaseInterface specifies the object interface of the
      *> BASE class."
      *> A class outside BASE implements BaseFactoryInterface, and BASE
      *> itself is used through both interfaces.
       IDENTIFICATION DIVISION.
       CLASS-ID. OWN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE BaseInterface
           INTERFACE BaseFactoryInterface.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS BaseFactoryInterface.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. New.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "OWN NEW"
           SET R TO NULL.
       END METHOD New.
       END FACTORY.
       END CLASS OWN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OWN CLASS BASE
           INTERFACE BaseInterface
           INTERFACE BaseFactoryInterface.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE BaseFactoryInterface.
       01 I USAGE OBJECT REFERENCE BaseInterface.
       01 U USAGE OBJECT REFERENCE.
       01 B USAGE OBJECT REFERENCE BASE.
       PROCEDURE DIVISION.
           SET F TO OWN
           INVOKE F "New" RETURNING U
           IF U = NULL DISPLAY "NULL" END-IF
           SET F TO BASE
           INVOKE F "New" RETURNING U
           IF U = NULL DISPLAY "NULL" ELSE DISPLAY "OBJECT" END-IF
           INVOKE BASE "New" RETURNING B
           SET I TO B
           INVOKE I "FactoryObject" RETURNING U
           IF U = F DISPLAY "BASE FACTORY" END-IF
           STOP RUN.
       END PROGRAM OWNM.
