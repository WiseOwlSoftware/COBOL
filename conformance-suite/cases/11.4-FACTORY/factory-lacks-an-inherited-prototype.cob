      *>--- conformance-case
      *> id: factory-lacks-an-inherited-prototype
      *> rules: [2002-SR-11.3.2-2, 2014-SR-11.4.2-2, SR-11.4.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: factory-lacks-an-inherited-prototype-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.4.3 SR2 (§2014:11.4.2 SR2, §2002:11.3.2 SR2): "Each
      *> method prototype in each implemented interface shall be such
      *> that the factory interface of this class conforms to all
      *> implemented interfaces." The factory has the method MB, whose
      *> prototype stands in the interface it names, and lacks MA, whose
      *> prototype that interface inherits. The interface has it too,
      *> §2023:9.3.10: "including any method specifications that the
      *> inherited definition or definitions inherited". Fails if only
      *> the prototypes written in the named interface are looked for.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FLIC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE FLIC "MB"
           STOP RUN.
       END PROGRAM FLIM.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FLIA.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
       END METHOD MA.
       END INTERFACE FLIA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FLIB INHERITS FROM FLIA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE FLIA.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
       END METHOD MB.
       END INTERFACE FLIB.
       IDENTIFICATION DIVISION.
       CLASS-ID. FLIC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE FLIB.
       IDENTIFICATION DIVISION.
<<     FACTORY. IMPLEMENTS FLIB.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
           DISPLAY "MB".
       END METHOD MB.
       END FACTORY.
       END CLASS FLIC.
