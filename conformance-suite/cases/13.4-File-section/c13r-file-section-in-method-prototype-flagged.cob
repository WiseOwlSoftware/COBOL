      *>--- conformance-case
      *> id: c13r-file-section-in-method-prototype-flagged
      *> rules: [2002-SR-13.3.2-1, 2014-SR-13.4.2-1, SR-13.4.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-file-section-in-object-legal
      *> source-format: fixed
      *>---
      *> §2023:13.4.3 SR1 "The file section may be specified in a
      *> function definition or a program definition. Within a class
      *> definition, the file section may be specified only in a factory
      *> definition or an instance definition, but not in a method
      *> definition."
      *> A file section stands within an interface definition, in its
      *> method prototype SPEAK. §2023:13.4.3 SR1 says that the file
      *> section shall not be specified within an interface definition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RFS02.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM C13RFS02.
       IDENTIFICATION DIVISION.
       CLASS-ID. C13RFSC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       FILE SECTION.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       PROCEDURE DIVISION.
       END METHOD M1.
       END OBJECT.
       END CLASS C13RFSC.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. C13RFSI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
<<     FILE SECTION. LINKAGE SECTION.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE C13RFSI.
