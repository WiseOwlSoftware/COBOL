      *>--- conformance-case
      *> id: factory-final-method-inherited-twice-control
      *> rules: [SR-11.3.3-6, 2014-SR-11.3.2-6, 2002-SR-11.2.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of factory-final-method-inherited-twice: neither
      *> factory method M1 is FINAL.
       IDENTIFICATION DIVISION.
       CLASS-ID. FFTWKA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "A-M1".
       END METHOD M1.
       END FACTORY.
       END CLASS FFTWKA.
       IDENTIFICATION DIVISION.
       CLASS-ID. FFTWKB.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "B-M1".
       END METHOD M1.
       END FACTORY.
       END CLASS FFTWKB.
       IDENTIFICATION DIVISION.
       CLASS-ID. FFTWKC INHERITS FROM FFTWKA FFTWKB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FFTWKA
           CLASS FFTWKB.
       END CLASS FFTWKC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FFTWKM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM FFTWKM.
