      *>--- conformance-case
      *> id: c13d-working-storage-in-method
      *> rules: [SR-13.5.3-1, 2014-SR-13.5.2-1, 2002-SR-13.4.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13d-working-storage-in-method-control
      *> source-format: fixed
      *>---
      *> §2023:13.5.3 SR1: within a class definition the
      *> working-storage section may be specified only in a factory or
      *> instance definition, not in a method definition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D571.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM C13D571.
       IDENTIFICATION DIVISION.
       CLASS-ID. C13D571K.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
<<     WORKING-STORAGE SECTION.
       01  X PIC 9.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD M1.
       END OBJECT.
       END CLASS C13D571K.
