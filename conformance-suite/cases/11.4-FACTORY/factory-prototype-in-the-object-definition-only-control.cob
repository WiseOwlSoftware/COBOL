      *>--- conformance-case
      *> id: factory-prototype-in-the-object-definition-only-control
      *> rules: [SR-11.4.3-2, 2014-SR-11.4.2-2, 2002-SR-11.3.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> factory-prototype-in-the-object-definition-only: SPEAK stands
      *> in the factory definition and LISTEN in the object definition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPOBKM.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM FPOBKM.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FPOBKI.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE FPOBKI.
       IDENTIFICATION DIVISION.
       CLASS-ID. FPOBKC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE FPOBKI.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS FPOBKI.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY".
       END METHOD SPEAK.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. LISTEN.
       PROCEDURE DIVISION.
           DISPLAY "OBJECT".
       END METHOD LISTEN.
       END OBJECT.
       END CLASS FPOBKC.
