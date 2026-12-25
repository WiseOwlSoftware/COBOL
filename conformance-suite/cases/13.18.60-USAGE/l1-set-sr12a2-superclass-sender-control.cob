      *>--- conformance-case
      *> id: l1-set-sr12a2-superclass-sender-control
      *> rules: [GR-13.18.60.4-22, SR-14.9.39.3-12, GR-9.3.8.2.1-p1,
      *>    2014-SR-14.9.35.2-12, 2014-GR-13.18.60.3-21,
      *>    2002-SR-14.8.35.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of l1-set-sr12a2-superclass-sender: the receiver is
      *> described with the class of the sender.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SETA2N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1A2NB
           CLASS L1A2ND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE OBJECT REFERENCE L1A2NB.
       01 D USAGE OBJECT REFERENCE L1A2NB.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE L1A2NB "NEW" RETURNING B.
           SET D TO B.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM L1SETA2N.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1A2NB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "BASE".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1A2NB.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1A2ND INHERITS FROM L1A2NB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1A2NB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DERIVED".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1A2ND.
