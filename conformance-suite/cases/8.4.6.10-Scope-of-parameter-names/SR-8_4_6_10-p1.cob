      *>--- conformance-case
      *> id: SR-8_4_6_10-p1
      *> rules: [SR-8.4.6.10-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.6.10. A reference to a parameter name outside its
      *> definition. A refusal: WiseOwl refuses the program at 2023 with
      *> COBOL0813; a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       CLASS-ID. HLD INHERITS FROM BASE USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS ELEM.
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
       01 X USAGE OBJECT REFERENCE ELEM.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PNM.
