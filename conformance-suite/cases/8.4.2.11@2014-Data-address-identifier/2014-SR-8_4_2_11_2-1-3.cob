      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-1-3
      *> rules: [2014-SR-8.4.2.11.2-1, 2002-SR-8.4.2.11.2-1,
      *>    SR-8.4.3.11.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-8_4_2_11_2-1-3-control
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.11.2 SR1, the same in §2002:8.4.2.11.2 SR1 and
      *> §2023:8.4.3.11.3 SR1: "Identifier-1 shall not be defined in the
      *> working-storage or file section of an object or a factory
      *> object." FW stands in the working-storage section of the factory
      *> object. The control takes the address of LP, an item of the
      *> local-storage section of the method, which the rule permits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR1FM.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM PSR1FM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PSR1F INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FW PIC X(4) VALUE "FACT".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. FM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  LP USAGE POINTER.
       PROCEDURE DIVISION.
<<         SET LP TO ADDRESS OF FW.
       END METHOD FM.
       END FACTORY.
       END CLASS PSR1F.
