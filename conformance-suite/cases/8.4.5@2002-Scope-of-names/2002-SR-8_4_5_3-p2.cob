      *>--- conformance-case
      *> id: 2002-SR-8_4_5_3-p2
      *> rules: [2002-SR-8.4.5.3-p2, SR-8.4.6.4-p2, GR-8.3.2.2.17-p1,
      *>    2014-SR-8.4.5.3-p2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the two
      *>    definitions stand in one compilation group"}
      *> control: 2002-SR-8_4_5_3-p2-control
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.3 p2, §2014:8.4.5.3 p2: "Class definitions
      *> within a compilation group shall have unique class-names";
      *> §2023:8.4.6.4 p2 says it of object class definitions and
      *> object-class-names.
      *> The compilation group defines the class ALPHA, and the
      *> marked line defines a class of the same name again.
      *> Fails if a compiler takes one of the two definitions without
      *> a word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02C453.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ALPHA.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE ALPHA "SHOW".
           STOP RUN.
       END PROGRAM S02C453.
       IDENTIFICATION DIVISION.
       CLASS-ID. ALPHA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       SHOW-P.
           DISPLAY "FROM ALPHA".
       END METHOD SHOW.
       END FACTORY.
       END CLASS ALPHA.
       IDENTIFICATION DIVISION.
<<     CLASS-ID. ALPHA. END CLASS ALPHA.
