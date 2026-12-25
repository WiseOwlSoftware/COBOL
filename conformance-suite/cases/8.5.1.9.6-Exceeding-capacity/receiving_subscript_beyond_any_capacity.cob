      *>--- conformance-case
      *> id: receiving_subscript_beyond_any_capacity
      *> rules: [GR-8.5.1.9.6-2, 2014-GR-8.5.1.6.3.6-2]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.9.6 2) (§2014:8.5.1.6.3.6 2)): "The fatal
      *> EC-BOUND-TABLE-LIMIT exception condition shall exist when an
      *> operation attempts to increase the capacity of a dynamic-capacity
      *> table to a value higher than the maximum capacity of the table
      *> based on the resources available at runtime."
      *> The operation is the implicit increase by a receiving subscript
      *> (§2023:8.5.1.9.3, §2014:8.5.1.6.3.2). No computer holds 10 ** 31
      *> occurrences, so the condition exists in every implementation: the
      *> capacity stays 1, the USE procedure runs, and the condition, a
      *> fatal one, ends the run unit before the last DISPLAY.
      *> Fails if the limit is tested in the SET statement alone.
       >>TURN EC-BOUND-TABLE-LIMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBLIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  E PIC X OCCURS DYNAMIC CAPACITY IN CAP FROM 1.
       01  N PIC 9(31) VALUE 9999999999999999999999999999999.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-TABLE-LIMIT.
       H-P.
           IF CAP = 1 DISPLAY "DECL CAP-UNCHANGED"
           ELSE DISPLAY "DECL CAP-CHANGED" END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       M.
           DISPLAY "START".
           MOVE "A" TO E (N).
           DISPLAY "AFTER".
           STOP RUN.
