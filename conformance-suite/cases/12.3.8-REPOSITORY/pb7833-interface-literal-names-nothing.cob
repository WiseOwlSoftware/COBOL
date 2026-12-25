      *>--- conformance-case
      *> id: pb7833-interface-literal-names-nothing
      *> rules: [SR-12.3.8.3-9, 2014-SR-12.3.7.2-9, 2002-SR-12.2.7.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7833-interface-literal-names-nothing-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7833. §2023:12.3.8.3 SR9a (§2014:12.3.7.2,
      *> §2002:12.2.7.2): "If literal-2 is specified, there shall be
      *> information in the external repository for the interface
      *> literal-2." "NOSUCH2" is the externalized name of no
      *> interface, so the specifier is refused; that a parameterized
      *> interface has the word PB7833I1 is no answer to the question
      *> about the literal.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB7833I1 USING PRM2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRM2.
       END INTERFACE PB7833I1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7833M4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         INTERFACE PB7833I1 AS "NOSUCH2".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7833M4.
