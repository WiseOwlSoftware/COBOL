      *>--- conformance-case
      *> id: dynamic_table_disagrees_with_clause
      *> rules: [GR-14.6.13.2-6]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.4, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.2 6): "When the internal format of a
      *> dynamic-capacity table, as defined by the implementor, is not
      *> correctly formed or does not agree with the corresponding
      *> OCCURS clause an EC-DATA-INCOMPATIBLE exception condition is
      *> set to exist." The main program builds the table GT of an
      *> external record with two elements of 2 characters. DYNTWIDE
      *> describes elements of 3 characters and DYNTMIN a table of at
      *> least 3 elements (FROM 3): the table does not agree with
      *> either OCCURS clause, the MOVE that sends an element raises
      *> the condition, and RESUME goes on after it, so W keeps its
      *> periods. DYNTSAME describes the table as the main program
      *> does: the MOVE is executed.
      *> Fails if a disagreement is not detected (W then shows AB), or
      *> if the condition is raised for the table that agrees.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNTMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DYNTREC  EXTERNAL.
           05  GH   PIC X(2).
           05  GT   PIC X(2) OCCURS DYNAMIC CAPACITY IN GC.
       PROCEDURE DIVISION.
       P1.
           MOVE "AB" TO GT (1)
           MOVE "CD" TO GT (2)
           CALL "DYNTWIDE"
           CALL "DYNTMIN"
           CALL "DYNTSAME"
           DISPLAY "END"
           STOP RUN.
       END PROGRAM DYNTMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNTWIDE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W        PIC X(4).
       01  DYNTREC  EXTERNAL.
           05  GH   PIC X(2).
           05  GT   PIC X(3) OCCURS DYNAMIC CAPACITY IN GC.
       PROCEDURE DIVISION.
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
           MOVE GT (1) TO W
           DISPLAY "DYNTWIDE [" W "]"
           GOBACK.
       END PROGRAM DYNTWIDE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNTMIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W        PIC X(4).
       01  DYNTREC  EXTERNAL.
           05  GH   PIC X(2).
           05  GT   PIC X(2) OCCURS DYNAMIC CAPACITY IN GC
               FROM 3.
       PROCEDURE DIVISION.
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
           MOVE GT (1) TO W
           DISPLAY "DYNTMIN [" W "]"
           GOBACK.
       END PROGRAM DYNTMIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNTSAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W        PIC X(4).
       01  DYNTREC  EXTERNAL.
           05  GH   PIC X(2).
           05  GT   PIC X(2) OCCURS DYNAMIC CAPACITY IN GC.
       PROCEDURE DIVISION.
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
           MOVE GT (1) TO W
           DISPLAY "DYNTSAME [" W "]"
           GOBACK.
       END PROGRAM DYNTSAME.
