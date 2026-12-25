      *>--- conformance-case
      *> id: address-of-program-class-name
      *> rules: [2002-SR-8.4.2.12.2-3, 2014-SR-8.4.2.13.2-3,
      *>    SR-8.4.3.13.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: address-of-program-class-name-ok
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.13.3 SR3 (the same in §2014:8.4.2.13.2 SR3 and
      *> §2002:8.4.2.12.2 SR3): "Program-prototype-name-1 shall be a
      *> program prototype specified in the REPOSITORY paragraph." The
      *> REPOSITORY paragraph specifies the name on the marked line,
      *> but as a class. Fails if every name that the paragraph
      *> specifies is accepted.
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
<<         SET PP TO ADDRESS OF PROGRAM APCNC
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM APCNM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCNP.
       PROCEDURE DIVISION.
       S-P.
           GOBACK.
       END PROGRAM APCNP.
