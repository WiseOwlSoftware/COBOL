      *>--- conformance-case
      *> id: dynamic_table_disagrees_with_clause
      *> rules: [GR-14.6.13.2-6, 2014-GR-14.6.12.2-6,
      *>    GR-14.6.13.1.6-T13.21, 2014-GR-14.6.12.1.5-T14.17]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.4, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.2 6): "When the internal format of a
      *> dynamic-capacity table, as defined by the implementor, is not
      *> correctly formed or does not agree with the corresponding
      *> OCCURS clause an EC-DATA-INCOMPATIBLE exception condition is
      *> set to exist." The method describes with FROM 3 the table that
      *> the program describes with FROM 1. The program passes the
      *> group by reference with INVOKE, which is legal: the groups are
      *> compatible (14.8.2.2), because "Two corresponding tables match
      *> when the byte length of their elements is equal and their
      *> elements are compatible" (8.5.1.12.3). A table of 2 elements
      *> does not agree with FROM 3: the MOVE that sends an element
      *> raises the condition, and RESUME goes on after it, so W keeps
      *> its periods. A table of 3 elements agrees and the MOVE is
      *> executed. The 2014 edition has the same rules (§2014:14.6.12.2
      *> 6), §2014:8.5.1.9.2).
      *> Fails if the disagreement is not detected (W then shows AB),
      *> or if the condition is raised for the table that agrees.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       CLASS-ID. DYNTCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  W        PIC X(4).
       LINKAGE SECTION.
       01  G.
           05  TH   PIC X(2).
           05  TX   PIC X(2) OCCURS DYNAMIC CAPACITY IN TC
               FROM 3.
       PROCEDURE DIVISION USING G.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       D1-P.
           DISPLAY "EC-DATA-INCOMPATIBLE"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "...." TO W
           MOVE TX (1) TO W
           DISPLAY "SENT [" W "]"
           GOBACK.
       END METHOD SHOW.
       END OBJECT.
       END CLASS DYNTCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNTMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DYNTCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O        USAGE OBJECT REFERENCE DYNTCLS.
       01  G.
           05  TH   PIC X(2).
           05  TX   PIC X(2) OCCURS DYNAMIC CAPACITY IN TC
               FROM 1.
       PROCEDURE DIVISION.
       P1.
           INVOKE DYNTCLS "NEW" RETURNING O
           MOVE "AB" TO TX (1)
           MOVE "CD" TO TX (2)
           DISPLAY "2 ELEMENTS"
           INVOKE O "SHOW" USING G
           MOVE "EF" TO TX (3)
           DISPLAY "3 ELEMENTS"
           INVOKE O "SHOW" USING G
           DISPLAY "END"
           STOP RUN.
       END PROGRAM DYNTMAIN.
