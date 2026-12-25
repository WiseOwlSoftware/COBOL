      *>--- conformance-case
      *> id: c13r-file-section-in-object-legal
      *> rules: [2002-SR-13.3.2-1, 2014-SR-13.4.2-1, SR-13.4.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The nearest legal forms of the file section placement rule whose
      *> violations are the flagged tests c13r-file-section-*: the file
      *> section stands in the object definition, and neither the method
      *> nor the method prototype of the interface has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RFSCL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM C13RFSCL.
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
       LINKAGE SECTION.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE C13RFSI.
