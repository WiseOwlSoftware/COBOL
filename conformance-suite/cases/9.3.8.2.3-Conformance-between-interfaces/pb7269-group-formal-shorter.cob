      *>--- conformance-case
      *> id: pb7269-group-formal-shorter
      *> rules: [GR-9.3.8.2.3-3, GR-9.3.7-p1, GR-9.3.8.2.3-p3,
      *>    GR-9.3.8.1-p1, 2014-GR-9.3.7-p1, 2014-GR-9.3.8.1.1-p1,
      *>    2014-GR-9.3.8.1.2-p2, 2002-GR-9.3.7.1.2-p2,
      *>    2002-GR-9.3.6-p1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the conformance
      *>    rules between interfaces are among those the warning
      *>    mechanism checks (§2023:4.2.2)"}
      *> control: pb7269_group_formal_conforms
      *> source-format: fixed
      *>---
      *> ISO §2023:9.3.8.2.3 (§2002:9.3.7.1.2): "An alphanumeric group
      *>   item that is not strongly typed is, for the purpose of
      *>   conformance checking, considered to be equivalent to an
      *>   elementary alphanumeric data item of the same length."
      *> GR3: "If the formal parameter of the method in interface-2 is
      *>   not an object reference, the corresponding formal parameter
      *>   in interface-1 has the same ALIGNED, ANY LENGTH, BLANK WHEN
      *>   ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE" ... clauses.
      *> The class's P is a group of 5 character positions, equivalent
      *>   to PIC X(5); the interface's P is PIC X(6). The PICTURE
      *>   clauses differ, so the object interface of PB69SC does not
      *>   conform to PB69SI and §2023:11.8.3 SR2 is violated: COBOL0841.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB69SI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(6).
       PROCEDURE DIVISION USING BY REFERENCE P.
       END METHOD SHOW.
       END INTERFACE PB69SI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB69SC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB69SI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB69SI.
       PROCEDURE DIVISION.
<<     METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P.
          05 P1 PIC X(2).
          05 P2 PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE P.
           DISPLAY P1 "/" P2.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB69SC.
