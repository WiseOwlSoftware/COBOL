      *>--- conformance-case
      *> id: implements-parameter-other-class
      *> rules: [GR-9.3.8.2.3-2, 2014-GR-9.3.8.1.2-2,
      *>    2002-GR-9.3.7.1.2-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: suite14_object_parameters_same_description
      *> source-format: fixed
      *>---
      *> §2023:9.3.8.2.3 2) c): "If the parameter in interface-2 is
      *> described with an object-class-name, the corresponding parameter
      *> in interface-1 is described with the same object-class-name".
      *> The parameter is of class IPOCX in the interface and of IPOCZ in
      *> the class. The two classes are unrelated and implement the same
      *> interface, and neither description has FACTORY or ONLY.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IPOCA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE IPOCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. IPOCX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IPOCA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IPOCA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS IPOCX.
       IDENTIFICATION DIVISION.
       CLASS-ID. IPOCZ INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IPOCA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IPOCA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS IPOCZ.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IPOCI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IPOCX.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE IPOCX.
       PROCEDURE DIVISION USING L1.
       END METHOD M1.
       END INTERFACE IPOCI.
       IDENTIFICATION DIVISION.
       CLASS-ID. IPOCK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IPOCI
           CLASS IPOCZ.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IPOCI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE IPOCZ.
       PROCEDURE DIVISION USING L1.
           DISPLAY "M1".
       END METHOD M1.
       END OBJECT.
       END CLASS IPOCK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IPOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IPOCK
           INTERFACE IPOCI
           CLASS IPOCX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE IPOCK.
       01 R USAGE OBJECT REFERENCE IPOCI.
       01 S USAGE OBJECT REFERENCE IPOCI.
       01 V1 USAGE OBJECT REFERENCE IPOCX.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE IPOCK "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" USING V1
           STOP RUN.
       END PROGRAM IPOC.
