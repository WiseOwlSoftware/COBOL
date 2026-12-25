      *>--- conformance-case
      *> id: class-inherits-an-expansion-of-its-expansion
      *> rules: [2002-SR-11.2.2-4]
      *> flag: {kind: syntax, at: [2002], conflict: "the class and the
      *>    class-specifier that makes its superclass an expansion of
      *>    one of its expansions"}
      *> control: g2002-class-inherits-its-own-expansion-control
      *> source-format: fixed
      *>---
      *> §2002:11.2.2 SR4: "Class-name-2 shall not be the name of a
      *> parameterized class that expands class-name-1 directly or
      *> indirectly". EXPTW2, the superclass of EXPCL2, expands EXPON2,
      *> which expands EXPCL2.
      *> No program breaks this sentence alone, as the test of the direct
      *> case says: the REPOSITORY paragraph of a class with a USING
      *> phrase shall not specify EXPANDS (§2002:12.2.7.2 SR3).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXPIT2.
       END CLASS EXPIT2.
       IDENTIFICATION DIVISION.
<<     CLASS-ID. EXPCL2 INHERITS FROM EXPTW2 USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS EXPIT2
           CLASS EXPCL2
           CLASS EXPON2 EXPANDS EXPCL2 USING EXPIT2
<<         CLASS EXPTW2 EXPANDS EXPON2 USING EXPIT2.
       END CLASS EXPCL2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPMN2.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM EXPMN2.
