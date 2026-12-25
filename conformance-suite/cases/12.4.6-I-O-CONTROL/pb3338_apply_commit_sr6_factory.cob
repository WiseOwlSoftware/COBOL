*>--- conformance-case
*> id: pb3338_apply_commit_sr6_factory
*> rules: [SR-12.4.6.3.3-6, SR-9.1.18.6-p1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb3338_apply_commit_sr6_factory-control
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> §2023:12.4.6.3.3 SR6 - "This clause shall not be specified in a class, factory, or interface
*> definition": a factory definition has it.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB3338F6 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "pb3338f6.dat"
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RK.
       I-O-CONTROL.
           APPLY COMMIT ON RELF. *> <<
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       END FACTORY.
       END CLASS PB3338F6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3338F6M.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB3338F6M.
