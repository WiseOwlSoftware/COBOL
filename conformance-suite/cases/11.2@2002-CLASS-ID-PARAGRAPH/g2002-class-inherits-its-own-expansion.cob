      *>--- conformance-case
      *> id: g2002-class-inherits-its-own-expansion
      *> rules: [2002-SR-11.2.2-4]
      *> flag: {kind: syntax, at: [2002], conflict: "the class and the
      *>    class-specifier that makes its superclass an expansion of
      *>    it"}
      *> control: g2002-class-inherits-its-own-expansion-control
      *> source-format: fixed
      *>---
      *> §2002:11.2.2 SR4 - "Class-name-2 shall not be the name of a
      *> parameterized class that expands class-name-1 directly or
      *> indirectly": EXPOF, the superclass of EXPCL, is an expansion of
      *> EXPCL. No program breaks this sentence alone: a class that can
      *> be expanded has a USING phrase, and the REPOSITORY paragraph of
      *> such a class shall not specify EXPANDS (§2002:12.2.7.2 SR3).
       IDENTIFICATION DIVISION.
       CLASS-ID. EXPITB.
       END CLASS EXPITB.
       IDENTIFICATION DIVISION.
<<     CLASS-ID. EXPCLB INHERITS FROM EXPOF USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS EXPITB
           CLASS EXPCLB
<<         CLASS EXPOF EXPANDS EXPCLB USING EXPITB.
       END CLASS EXPCLB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPMNB.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM EXPMNB.
