      *>--- conformance-case
      *> id: address-of-prototype-not-in-repository-control
      *> rules: [2002-SR-8.4.2.12.2-3, 2014-SR-8.4.2.13.2-3,
      *>    SR-8.4.3.13.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of address-of-prototype-not-in-repository: the
      *> address is that of APNR1, the program prototype that the
      *> REPOSITORY paragraph specifies; the CALL activates that
      *> program.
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
           SET PP TO ADDRESS OF PROGRAM APNR1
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
