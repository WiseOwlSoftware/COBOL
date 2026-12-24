      *>--- conformance-case
      *> id: suite14_dynamic_table_subscript_beyond_limit
      *> rules: [2014-GR-8.5.1.6.3.6-2, GR-8.5.1.9.6-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.5.1.6.3.6 GR2 (§2023:8.5.1.9.6 GR2): "The fatal
      *> EC-BOUND-TABLE-LIMIT exception condition shall exist when an
      *> operation attempts to increase the capacity of a
      *> dynamic-capacity table to a value higher than the maximum
      *> capacity of the table".
      *> The operation is the implicit increase by a receiving
      *> subscript of 3 000 000 000. The maximum is the implementor's,
      *> so this test is of WiseOwl alone. The declarative finds the
      *> capacity unchanged; the run unit then ends, so AFTER is not
      *> displayed. No test shows a limit set by the resources of the
      *> run: it depends on the computer.
       >>TURN EC-BOUND-TABLE-LIMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5B5AEBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           02  E PIC X OCCURS DYNAMIC CAPACITY IN C FROM 1.
       01  N PIC 9(10) VALUE 3000000000.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-TABLE-LIMIT.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           IF C = 1 DISPLAY "UNCHANGED" END-IF.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "A" TO E (N)
           DISPLAY "AFTER"
           STOP RUN.
