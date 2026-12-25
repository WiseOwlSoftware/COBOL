      *>--- conformance-case
      *> id: SR-8_4_6_10-p1-interface
      *> rules: [SR-8.4.6.10-p1, 2014-SR-8.4.5.9-p1,
      *>    2002-SR-8.4.5.9-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: SR-8_4_6_10-p1-interface-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.10: "Parameter-names may be referenced only within
      *> the class definition or interface definition in which they are
      *> specified in the USING phrase". ELEM is the parameter-name of
      *> the interface IFP, and the marked entry of the program after it
      *> references that name.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFP USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ELEM.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01  X USAGE OBJECT REFERENCE ELEM.
       PROCEDURE DIVISION USING X.
       END METHOD PUT.
       END INTERFACE IFP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PNI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X USAGE OBJECT REFERENCE ELEM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PNI.
