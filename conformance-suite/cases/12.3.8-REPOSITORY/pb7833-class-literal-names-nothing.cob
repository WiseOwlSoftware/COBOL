      *>--- conformance-case
      *> id: pb7833-class-literal-names-nothing
      *> rules: [SR-12.3.8.3-6, 2014-SR-12.3.7.2-6, 2002-SR-12.2.7.2-6]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: pb7833-class-literal-names-nothing-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7833. §2023:12.3.8.3 SR6 (§2014:12.3.7.2,
      *> §2002:12.2.7.2): "If literal-1 is specified, there shall be
      *> information in the external repository for the class
      *> literal-1." "NOSUCH" is the externalized name of no class, so
      *> the specifier is refused; that a parameterized class has the
      *> word PB7833K1 is no answer to the question about the literal.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7833K1 INHERITS FROM BASE USING PRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PRM.
       END CLASS PB7833K1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7833M3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         CLASS PB7833K1 AS "NOSUCH".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7833M3.
