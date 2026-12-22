*>--- conformance-case
*> id: pb7724-call-unanswered-prototype
*> rules: [SR-12.3.8.3-14]
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7724PN.
      *> 12.3.8.3 SR14 (2002 12.2.7.2 SR14, 2014 12.3.7.2 SR14): no program prototype, no program
      *> definition specified before and no external repository answers the specifier.
      *> The refusal cites the rule of the edition in force (kb/Work PB7724).
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. PROGRAM PB7724NO.
       PROCEDURE DIVISION.
       MAIN.
           CALL PB7724NO.
           CALL PB7724NN.
           STOP RUN.
