      *>--- conformance-case
      *> id: class-inherits-an-interface-control
      *> rules: [2002-SR-11.2.2-2, 2014-SR-11.3.2-2, SR-11.3.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of class-inherits-an-interface: the name is that of
      *> a class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CIIMK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM CIIMK.
       IDENTIFICATION DIVISION.
       CLASS-ID. CIIAK.
       END CLASS CIIAK.
       IDENTIFICATION DIVISION.
       CLASS-ID. CIICK INHERITS FROM CIIAK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CIIAK.
       END CLASS CIICK.
