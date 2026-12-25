      *>--- conformance-case
      *> id: 2014-GR-14_9_35_3-31
      *> rules: [2014-GR-14.9.35.3-31, GR-14.9.39.4-31]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.4, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.3 GR31 (§2023:14.9.39.4 GR31): the SET of a
      *> capacity "shall not be executed during the execution of a SEARCH
      *> statement referring to the same table"; else EC-FLOW-SEARCH is
      *> set to exist "and the SET statement is not executed".
      *> While the SEARCH ALL of E runs, SET CAP2 changes another table
      *> and is executed, with no condition; SET CAP changes the table
      *> of E: the condition exists once and CAP stays 3.
      *> Fails if any dynamic table set during a SEARCH raises it, or if
      *> the capacity of E is changed.
       >>TURN EC-FLOW-SEARCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR31ARMS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 E PIC 9 OCCURS DYNAMIC CAPACITY IN CAP FROM 3 TO 8
             ASCENDING KEY E INDEXED BY IX.
       01 H.
          05 F PIC 9 OCCURS DYNAMIC CAPACITY IN CAP2 FROM 1 TO 8.
       01 N PIC Z.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-SEARCH.
       S-H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 1 TO E (1)
           MOVE 2 TO E (2)
           MOVE 3 TO E (3)
           SEARCH ALL E
               WHEN E (IX) = 2
                   SET CAP2 TO 5
                   SET CAP TO 6
           END-SEARCH
           MOVE CAP TO N
           DISPLAY "CAP=" N
           MOVE CAP2 TO N
           DISPLAY "CAP2=" N
           STOP RUN.
