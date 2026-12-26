      *>--- conformance-case
      *> id: 2014-FMT-13_6_1-type-declaration
      *> rules: [2014-FMT-13.6.1, 2014-FMT-13.2.1, 2002-FMT-13.5.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2014:13.6.1: the general format of the Local-Storage Section
      *> has a type-declaration-entry among its entries; here it stands
      *> before a record of the type and a 77-level entry.
      *> Derivation: V has the items of T, with the values its VALUE
      *> clauses give.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSTYPE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  T TYPEDEF.
           05  A PIC X(2) VALUE "AB".
           05  B PIC X(3) VALUE "CDE".
       01  V TYPE T.
       77  L PIC X VALUE "L".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A OF V "/" B OF V "/" L
           STOP RUN.
