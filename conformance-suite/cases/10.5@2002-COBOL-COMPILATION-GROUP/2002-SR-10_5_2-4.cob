      *>--- conformance-case
      *> id: 2002-SR-10_5_2-4
      *> rules: [2002-SR-10.5.2-4, 2002-SR-A-p3]
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-10_5_2-4-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:10.5.2 SR4 - "The data division of a method in a class
      *> definition shall not contain a communication section": the
      *> method M1 of the class has one. A communication section is
      *> obsolete at 2002, so the control marks the one it writes in a
      *> program.
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS1.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
<<     COMMUNICATION SECTION.
       PROCEDURE DIVISION.
           EXIT METHOD.
       END METHOD M1.
       END FACTORY.
       END CLASS CLS1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S2SR104M.
       ENVIRONMENT DIVISION.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S2SR104M.
