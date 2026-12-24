      *>--- conformance-case
      *> id: 2002-SR-8_4_5_4-p2
      *> rules: [2002-SR-8.4.5.4-p2, 2014-SR-8.4.5.4-p2, SR-8.4.6.5-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_4_5_4-p2-control
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.4 p2: "The methods declared in a class
      *> definition shall have unique method-names within that class
      *> definition"; §2014:8.4.5.4 p2 and §2023:8.4.6.5 p2 ask for
      *> unique method resolution signatures.
      *> The factory definition declares the method M1, and the
      *> marked line declares M1 again. Neither has a parameter, so
      *> they have one name and one signature.
      *> Fails if a compiler takes one of the two methods without a
      *> word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02C454.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02C454K.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S02C454K "M1".
           STOP RUN.
       END PROGRAM S02C454.
       IDENTIFICATION DIVISION.
       CLASS-ID. S02C454K.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       M1-P.
           DISPLAY "FROM M1".
       END METHOD M1.
<<     METHOD-ID. M1. PROCEDURE DIVISION. END METHOD M1.
       END FACTORY.
       END CLASS S02C454K.
