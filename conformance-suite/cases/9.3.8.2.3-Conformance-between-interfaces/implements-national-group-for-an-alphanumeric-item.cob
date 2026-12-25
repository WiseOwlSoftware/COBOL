      *>--- conformance-case
      *> id: implements-national-group-for-an-alphanumeric-item
      *> rules: [GR-9.3.8.2.3-p3, 2014-GR-9.3.8.1.2-p2,
      *>    2002-GR-9.3.7.1.2-p2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the conformance
      *>    rules between interfaces are among those the warning
      *>    mechanism checks (§2023:4.2.2)"}
      *> control: implements-national-group-for-an-alphanumeric-item-control
      *> source-format: fixed
      *>---
      *> §2023:9.3.8.2.3 (§2014:9.3.8.1.2, §2002:9.3.7.1.2): "An
      *> alphanumeric group item that is not strongly typed is, for the
      *> purpose of conformance checking, considered to be equivalent
      *> to an elementary alphanumeric data item of the same length."
      *> The parameter of the class is a national group, and so no
      *> alphanumeric one; that of the prototype is PIC X(6). Both are
      *> of 6 bytes where a national character has 2.
      *> Fails if every group that is not strongly typed is taken for
      *> an alphanumeric item of its length in bytes.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. NATGRI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(6).
       PROCEDURE DIVISION USING BY REFERENCE P.
       END METHOD M.
       END INTERFACE NATGRI.
       IDENTIFICATION DIVISION.
       CLASS-ID. NATGRC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE NATGRI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS NATGRI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P GROUP-USAGE NATIONAL.
          05 P1 PIC N(3).
       PROCEDURE DIVISION USING BY REFERENCE P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS NATGRC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATGRM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONFORMS"
           STOP RUN.
       END PROGRAM NATGRM.
