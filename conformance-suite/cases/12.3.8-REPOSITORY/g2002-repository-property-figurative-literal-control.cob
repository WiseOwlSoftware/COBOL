      *>--- conformance-case
      *> id: g2002-repository-property-figurative-literal-control
      *> rules: [SR-12.3.8.3-2, 2014-SR-12.3.7.2-2, 2002-SR-12.2.7.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-repository-property-figurative-literal:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. RLPCLBK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 7 PROPERTY.
       01 Y PIC 9 VALUE 8 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS RLPCLBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLPMNBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RLPCLBK
           PROPERTY PZ AS "Z".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RLPMNBK.
