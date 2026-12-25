      *>--- conformance-case
      *> id: g2002-repository-property-figurative-literal
      *> rules: [SR-12.3.8.3-2, 2014-SR-12.3.7.2-2, 2002-SR-12.2.7.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2002-repository-property-figurative-literal-control
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR2 - "shall be neither figurative constants nor
      *> zero-length literals": ALL "Z", the literal of the PROPERTY
      *> phrase, is a figurative constant. The class has a property Z,
      *> so the literal is all that is wrong.
       IDENTIFICATION DIVISION.
       CLASS-ID. RLPCLB INHERITS FROM BASE.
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
       END CLASS RLPCLB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLPMNB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RLPCLB
<<         PROPERTY PZ AS ALL "Z".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM RLPMNB.
