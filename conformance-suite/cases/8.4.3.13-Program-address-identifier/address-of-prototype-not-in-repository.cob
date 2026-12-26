      *>--- conformance-case
      *> id: address-of-prototype-not-in-repository
      *> rules: [2002-SR-8.4.2.12.2-3, 2014-SR-8.4.2.13.2-3,
      *>    SR-8.4.3.13.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: address-of-prototype-not-in-repository-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.13.3 SR3 (§2014:8.4.2.13.2, §2002:8.4.2.12.2):
      *> "Program-prototype-name-1 shall be a program prototype
      *> specified in the REPOSITORY paragraph." APNR2 is a program
      *> prototype of the compilation group, and its program follows;
      *> the REPOSITORY paragraph specifies APNR1 alone. Fails if the
      *> name is sought among all prototypes of the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APNR1 IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM APNR1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APNR2 IS PROTOTYPE.
       PROCEDURE DIVISION.
       END PROGRAM APNR2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APNRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM APNR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       P1.
<<         SET PP TO ADDRESS OF PROGRAM APNR2
           CALL PP
           STOP RUN.
       END PROGRAM APNRM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APNR1.
       PROCEDURE DIVISION.
           DISPLAY "ONE"
           GOBACK.
       END PROGRAM APNR1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APNR2.
       PROCEDURE DIVISION.
           DISPLAY "TWO"
           GOBACK.
       END PROGRAM APNR2.
