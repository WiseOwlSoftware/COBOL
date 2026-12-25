      *>--- conformance-case
      *> id: g2002-class-inherits-itself-through-two-classes
      *> rules: [SR-11.3.3-4, 2014-SR-11.3.2-4, 2002-SR-11.2.2-4]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the three
      *>    classes of the cycle, each of which inherits from itself
      *>    through the other two"}
      *> control: g2002-class-inherits-itself-through-two-classes-control
      *> source-format: fixed
      *>---
      *> §2023:11.3.3 SR4 - "shall not inherit from object-class-name-1
      *> directly or indirectly": CYCLB, from which CYCLA inherits,
      *> inherits from CYCLA through CYCLC.
       IDENTIFICATION DIVISION.
<<     CLASS-ID. CYCLAB INHERITS FROM CYCLBB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CYCLBB.
       END CLASS CYCLAB.
       IDENTIFICATION DIVISION.
<<     CLASS-ID. CYCLBB INHERITS FROM CYCLCB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CYCLCB.
       END CLASS CYCLBB.
       IDENTIFICATION DIVISION.
<<     CLASS-ID. CYCLCB INHERITS FROM CYCLAB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CYCLAB.
       END CLASS CYCLCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CYCLMB.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM CYCLMB.
