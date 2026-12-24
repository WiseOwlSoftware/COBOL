      *>--- conformance-case
      *> id: SR-8_4_6_10-p1
      *> rules: [SR-8.4.6.10-p1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: SR-8_4_6_10-p1-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.10: "Parameter-names may be referenced only
      *> within the class definition or interface definition in which
      *> they are specified in the USING phrase".
      *> ELEM is the parameter-name of the class HLD, and the marked
      *> entry of the program after it references that name.
      *> Fails if a compiler keeps the parameter-name for the rest of
      *> the compilation group.
       IDENTIFICATION DIVISION.
       CLASS-ID. HLD INHERITS FROM BASE USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS ELEM.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM USAGE OBJECT REFERENCE ELEM.
       END OBJECT.
       END CLASS HLD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PNM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 X USAGE OBJECT REFERENCE ELEM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM PNM.
