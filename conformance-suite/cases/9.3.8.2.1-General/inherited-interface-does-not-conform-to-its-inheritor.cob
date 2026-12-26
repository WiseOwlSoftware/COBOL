      *>--- conformance-case
      *> id: inherited-interface-does-not-conform-to-its-inheritor
      *> rules: [2002-GR-9.3.7.1-p1, 2014-GR-9.3.8.1-p1,
      *>    GR-9.3.8.2.1-p1, 2002-SR-14.8.35.2-10,
      *>    2014-SR-14.9.35.2-10, SR-14.9.39.3-10]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the SET statement
      *>    uses the relation in the direction it does not have, seen in
      *>    the descriptions of its two operands"}
      *> control: inherited-interface-does-not-conform-to-its-inheritor-control
      *> source-format: fixed
      *>---
      *> §2023:9.3.8.2.1 (§2014:9.3.8.1, §2002:9.3.7.1): "Conformance is
      *> a unidirectional relation from one interface to another
      *> interface". IHNMORE inherits the method of IHNBASE and adds one,
      *> so IHNMORE conforms to IHNBASE; IHNBASE has no method PONG and
      *> does not conform to IHNMORE. An object known by IHNBASE alone
      *> cannot be used as an IHNMORE, and §2023:14.9.39.3 SR10 a) takes
      *> no such sender. The control has the two operands the other way.
      *> Fails if any two interfaces that inheritance relates are taken.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IHNBASE.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE IHNBASE.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IHNMORE INHERITS FROM IHNBASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IHNBASE.
       PROCEDURE DIVISION.
       METHOD-ID. PONG.
       PROCEDURE DIVISION.
       END METHOD PONG.
       END INTERFACE IHNMORE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IHNPRG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IHNBASE
           INTERFACE IHNMORE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R-BASE USAGE OBJECT REFERENCE IHNBASE.
       01 R-MORE USAGE OBJECT REFERENCE IHNMORE.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET R-MORE TO R-BASE
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM IHNPRG.
