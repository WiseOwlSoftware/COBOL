      *>--- conformance-case
      *> id: pb7269-group-formal-vs-justified
      *> rules: [GR-9.3.8.2.3-3, 2014-GR-9.3.8.1.2-3,
      *>    2014-GR-9.3.8.1.2-p2]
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
      *> The class's P is a group of 6 character positions, equivalent
      *>   to an elementary PIC X(6) item, which has no JUSTIFIED
      *>   clause; the interface's P is PIC X(6) JUSTIFIED. The JUSTIFIED
      *>   clauses differ, so the object interface of PB69JC does not
      *>   conform to PB69JI and §2023:11.8.3 SR2 is violated: COBOL0841.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB69JI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(6) JUSTIFIED RIGHT.
       PROCEDURE DIVISION USING BY REFERENCE P.
       END METHOD SHOW.
       END INTERFACE PB69JI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB69JC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB69JI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB69JI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P.
          05 P1 PIC X(3).
          05 P2 PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE P.
           DISPLAY P1 "/" P2.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB69JC.
