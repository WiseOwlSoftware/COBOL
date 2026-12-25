      *>--- conformance-case
      *> id: factory-final-method-inherited-twice
      *> rules: [SR-11.3.3-6, 2014-SR-11.3.2-6, 2002-SR-11.2.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: factory-final-method-inherited-twice-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.3.3 SR6: "If two or more different methods with the
      *> same name are inherited, none of them may be specified with
      *> the FINAL clause." Both methods M1 are methods of a factory,
      *> and the one of FFTWA is FINAL. The class that inherits both is
      *> marked. Fails if the inherited methods of the object
      *> definitions alone are compared.
       IDENTIFICATION DIVISION.
       CLASS-ID. FFTWA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1 FINAL.
       PROCEDURE DIVISION.
           DISPLAY "A-M1".
       END METHOD M1.
       END FACTORY.
       END CLASS FFTWA.
       IDENTIFICATION DIVISION.
       CLASS-ID. FFTWB.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "B-M1".
       END METHOD M1.
       END FACTORY.
       END CLASS FFTWB.
       IDENTIFICATION DIVISION.
<<     CLASS-ID. FFTWC INHERITS FROM FFTWA FFTWB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FFTWA
           CLASS FFTWB.
       END CLASS FFTWC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FFTWM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM FFTWM.
