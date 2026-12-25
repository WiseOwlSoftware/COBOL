      *>--- conformance-case
      *> id: interface_inherits_several_through_levels
      *> rules: [GR-9.3.10-p1, FMT-11.6.2, GR-11.6.4-2, DOC-A.4.10-2,
      *>    FMT-10.6.1]
      *> accept: {from: 2023}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:9.3.10 p1 (GR-9.3.10-p1): "Interface
      *> inheritance is a mechanism for using one or more interface
      *> definitions as the basis for another interface."
      *> An interface inheriting two interfaces, one of which inherits
      *> another, has all their method specifications: every method is
      *> invoked through it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12IP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12IC
           INTERFACE S12I2
           INTERFACE S12I4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S12I4.
       01 P USAGE OBJECT REFERENCE S12I2.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S12IC "NEW" RETURNING O
           INVOKE O "MA"
           INVOKE O "MB"
           INVOKE O "MC"
           INVOKE O "MD"
           SET P TO O
           INVOKE P "MB"
           STOP RUN.
       END PROGRAM S12IP.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S12I1.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
       END METHOD MA.
       END INTERFACE S12I1.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S12I2.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
       END METHOD MB.
       END INTERFACE S12I2.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S12I3 INHERITS FROM S12I1 S12I2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE S12I1
           INTERFACE S12I2.
       PROCEDURE DIVISION.
       METHOD-ID. MC.
       PROCEDURE DIVISION.
       END METHOD MC.
       END INTERFACE S12I3.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S12I4 INHERITS FROM S12I3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE S12I3.
       PROCEDURE DIVISION.
       METHOD-ID. MD.
       PROCEDURE DIVISION.
       END METHOD MD.
       END INTERFACE S12I4.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12IC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE S12I4.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS S12I4.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
           DISPLAY "A".
       END METHOD MA.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
           DISPLAY "B".
       END METHOD MB.
       METHOD-ID. MC.
       PROCEDURE DIVISION.
           DISPLAY "C".
       END METHOD MC.
       METHOD-ID. MD.
       PROCEDURE DIVISION.
           DISPLAY "D".
       END METHOD MD.
       END OBJECT.
       END CLASS S12IC.
