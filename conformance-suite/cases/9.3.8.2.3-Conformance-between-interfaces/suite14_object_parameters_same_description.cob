      *>--- conformance-case
      *> id: suite14_object_parameters_same_description
      *> rules: [GR-9.3.8.2.3-2, 2014-GR-9.3.8.1.2-2,
      *>    2002-GR-9.3.7.1.2-2, GR-9.3.8.2.3-p1, 2014-GR-9.3.8.1.2-p1,
      *>    2002-GR-9.3.7.1.2-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:9.3.8.1.2 GR2: "If the parameter in interface-2 is
      *> described with an interface-name, the corresponding parameter
      *> in interface-1 is described with the same interface- name."
      *> §2014:9.3.8.1.2 p1: "If an interface interface-1 and an
      *> interface interface-2 are the same interface, they conform to
      *> each other."
      *> Each parameter of the class is described as the interface
      *> describes it: universal, with an interface-name, with a
      *> class-name, and with a class-name and FACTORY or ONLY. The
      *> class conforms, and the interface reference R is set to S,
      *> whose interface is the same one and so conforms to it. The
      *> control of the cases in which one description differs.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W19P6CM5A.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE W19P6CM5A.
       IDENTIFICATION DIVISION.
       CLASS-ID. W19P6CM5X INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W19P6CM5A.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W19P6CM5A.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS W19P6CM5X.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W19P6CM5I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE W19P6CM5A
           CLASS W19P6CM5X.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING L1.
       END METHOD M1.
       METHOD-ID. M2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L2 USAGE OBJECT REFERENCE W19P6CM5A.
       PROCEDURE DIVISION USING L2.
       END METHOD M2.
       METHOD-ID. M3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L3 USAGE OBJECT REFERENCE W19P6CM5X.
       PROCEDURE DIVISION USING L3.
       END METHOD M3.
       METHOD-ID. M4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L4 USAGE OBJECT REFERENCE FACTORY OF W19P6CM5X.
       PROCEDURE DIVISION USING L4.
       END METHOD M4.
       METHOD-ID. M5.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L5 USAGE OBJECT REFERENCE W19P6CM5X ONLY.
       PROCEDURE DIVISION USING L5.
       END METHOD M5.
       END INTERFACE W19P6CM5I.
       IDENTIFICATION DIVISION.
       CLASS-ID. W19P6CM5K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W19P6CM5I
           INTERFACE W19P6CM5A
           CLASS W19P6CM5X.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W19P6CM5I.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING L1.
           DISPLAY "M1".
       END METHOD M1.
       METHOD-ID. M2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L2 USAGE OBJECT REFERENCE W19P6CM5A.
       PROCEDURE DIVISION USING L2.
           DISPLAY "M2".
       END METHOD M2.
       METHOD-ID. M3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L3 USAGE OBJECT REFERENCE W19P6CM5X.
       PROCEDURE DIVISION USING L3.
           DISPLAY "M3".
       END METHOD M3.
       METHOD-ID. M4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L4 USAGE OBJECT REFERENCE FACTORY OF W19P6CM5X.
       PROCEDURE DIVISION USING L4.
           DISPLAY "M4".
       END METHOD M4.
       METHOD-ID. M5.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L5 USAGE OBJECT REFERENCE W19P6CM5X ONLY.
       PROCEDURE DIVISION USING L5.
           DISPLAY "M5".
       END METHOD M5.
       END OBJECT.
       END CLASS W19P6CM5K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W19P6CM5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W19P6CM5K
           INTERFACE W19P6CM5I
           INTERFACE W19P6CM5A
           CLASS W19P6CM5X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W19P6CM5K.
       01 R USAGE OBJECT REFERENCE W19P6CM5I.
       01 S USAGE OBJECT REFERENCE W19P6CM5I.
       01 V1 USAGE OBJECT REFERENCE.
       01 V2 USAGE OBJECT REFERENCE W19P6CM5A.
       01 V3 USAGE OBJECT REFERENCE W19P6CM5X.
       01 V4 USAGE OBJECT REFERENCE FACTORY OF W19P6CM5X.
       01 V5 USAGE OBJECT REFERENCE W19P6CM5X ONLY.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W19P6CM5K "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" USING V1
           INVOKE S "M2" USING V2
           INVOKE S "M3" USING V3
           INVOKE S "M4" USING V4
           INVOKE S "M5" USING V5
           STOP RUN.
       END PROGRAM W19P6CM5.
