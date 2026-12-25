      *>--- conformance-case
      *> id: pb5580-final-inherited-twice-control
      *> rules: [2002-SR-11.2.2-6, SR-11.3.3-6, 2014-SR-11.3.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of pb5580-final-inherited-twice:
      *> the same program without the violation: neither M1 is FINAL.
       IDENTIFICATION DIVISION.
       CLASS-ID. P58FAK.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "A-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS P58FAK.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58FBK.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "B-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS P58FBK.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58FCK INHERITS FROM P58FAK P58FBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58FAK
           CLASS P58FBK.
       END CLASS P58FCK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P58FMK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM P58FMK.
