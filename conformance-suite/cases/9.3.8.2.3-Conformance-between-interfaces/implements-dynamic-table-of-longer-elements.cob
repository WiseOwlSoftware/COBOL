      *>--- conformance-case
      *> id: implements-dynamic-table-of-longer-elements
      *> rules: [GR-9.3.8.2.3-p4, 2014-GR-9.3.8.1.2-p3]
      *> flag: {kind: syntax, at: {from: 2014}, why: "the conformance
      *>    rules between interfaces are among those the warning
      *>    mechanism checks (§2023:4.2.2)"}
      *> control: implements-dynamic-table-of-longer-elements-control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:9.3.8.2.3 (§2014:9.3.8.1.2): "Variable-length groups
      *> conform if they are compatible groups". The tables E of both
      *> groups are dynamic-capacity tables at the same relative byte
      *> position, so they correspond, but they do not match: "Two
      *> corresponding tables match when the byte length of their
      *> elements is equal" (§2023:8.5.1.12.3). The elements have 2
      *> and 3 characters.
      *> Fails if only the places of the variable-length items are
      *> compared.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. DYNELI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P.
          05 H PIC X(2).
          05 E PIC X(2) OCCURS DYNAMIC FROM 1 TO 4.
       PROCEDURE DIVISION USING BY REFERENCE P.
       END METHOD M.
       END INTERFACE DYNELI.
       IDENTIFICATION DIVISION.
       CLASS-ID. DYNELC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE DYNELI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS DYNELI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P.
          05 H PIC X(2).
          05 E PIC X(3) OCCURS DYNAMIC FROM 1 TO 4.
       PROCEDURE DIVISION USING BY REFERENCE P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS DYNELC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNELM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONFORMS"
           STOP RUN.
       END PROGRAM DYNELM.
