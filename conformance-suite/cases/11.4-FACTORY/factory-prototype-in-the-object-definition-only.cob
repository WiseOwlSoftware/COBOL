      *>--- conformance-case
      *> id: factory-prototype-in-the-object-definition-only
      *> rules: [SR-11.4.3-2, 2014-SR-11.4.2-2, 2002-SR-11.3.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control:
      *>    factory-prototype-in-the-object-definition-only-control
      *> source-format: fixed
      *>---
      *> §2023:11.4.3 SR2 (§2014:11.4.2 SR2, §2002:11.3.2 SR2): "Each
      *> method prototype in each implemented interface shall be such
      *> that the factory interface of this class conforms to all
      *> implemented interfaces". The class has a method SPEAK, but in
      *> its object definition: the factory interface has none. Fails
      *> if the prototype is looked for among all the methods of the
      *> class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPOBM.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM FPOBM.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. FPOBI.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE FPOBI.
       IDENTIFICATION DIVISION.
       CLASS-ID. FPOBC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE FPOBI.
       IDENTIFICATION DIVISION.
<<     FACTORY. IMPLEMENTS FPOBI.
       PROCEDURE DIVISION.
       METHOD-ID. LISTEN.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY".
       END METHOD LISTEN.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "OBJECT".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS FPOBC.
