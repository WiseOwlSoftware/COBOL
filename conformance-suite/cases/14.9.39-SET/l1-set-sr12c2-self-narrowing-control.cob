      *>--- conformance-case
      *> id: l1-set-sr12c2-self-narrowing-control
      *> rules: [SR-14.9.39.3-12, 2014-SR-14.9.35.2-12,
      *>    2002-SR-14.8.35.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of l1-set-sr12c2-self-narrowing: the receiver is
      *> described with the class that contains the SET statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SETC2N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C2NB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE L1C2NB.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE L1C2NB "NEW" RETURNING O.
           INVOKE O "GRAB".
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM L1SETC2N.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C2NB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS L1C2ND.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE L1C2NB.
       PROCEDURE DIVISION.
       METHOD-ID. GRAB.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO SELF.
       END METHOD GRAB.
       END OBJECT.
       END CLASS L1C2NB.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C2ND INHERITS FROM L1C2NB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C2NB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING".
       END METHOD PING.
       END OBJECT.
       END CLASS L1C2ND.
