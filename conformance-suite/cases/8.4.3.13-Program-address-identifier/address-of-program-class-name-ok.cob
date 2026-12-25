      *>--- conformance-case
      *> id: address-of-program-class-name-ok
      *> rules: [2002-SR-8.4.2.12.2-3, 2014-SR-8.4.2.13.2-3,
      *>    SR-8.4.3.13.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of address-of-program-class-name: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCNP IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM APCNP.
       IDENTIFICATION DIVISION.
       CLASS-ID. APCNC.
       END CLASS APCNC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS APCNC
           PROGRAM APCNP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO ADDRESS OF PROGRAM APCNP
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM APCNM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCNP.
       PROCEDURE DIVISION.
       S-P.
           GOBACK.
       END PROGRAM APCNP.
