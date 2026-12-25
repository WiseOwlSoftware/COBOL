      *>--- conformance-case
      *> id: object-lacks-an-inherited-prototype
      *> rules: [2002-SR-11.7.2-2, 2014-SR-11.8.2-2, SR-11.8.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: object-lacks-an-inherited-prototype-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.8.3 SR2 (§2014:11.8.2 SR2, §2002:11.7.2 SR2): "Each
      *> method prototype in each implemented interface shall be such
      *> that the object interface of this class conforms to all
      *> implemented interfaces." The object has the method MB, whose
      *> prototype stands in the interface it names, and lacks MA, whose
      *> prototype that interface inherits. The interface has it too,
      *> §2023:9.3.10: "including any method specifications that the
      *> inherited definition or definitions inherited". Fails if only
      *> the prototypes written in the named interface are looked for.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OLIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OLIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE OLIC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE OLIC "NEW" RETURNING O
           INVOKE O "MB"
           STOP RUN.
       END PROGRAM OLIM.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. OLIA.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
       END METHOD MA.
       END INTERFACE OLIA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. OLIB INHERITS FROM OLIA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE OLIA.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
       END METHOD MB.
       END INTERFACE OLIB.
       IDENTIFICATION DIVISION.
       CLASS-ID. OLIC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE OLIB.
       IDENTIFICATION DIVISION.
<<     OBJECT. IMPLEMENTS OLIB.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
           DISPLAY "MB".
       END METHOD MB.
       END OBJECT.
       END CLASS OLIC.
