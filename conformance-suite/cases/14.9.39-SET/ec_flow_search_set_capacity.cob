*>--- conformance-case
*> id: ec_flow_search_set_capacity
*> rules: [GR-14.9.39.4-31, DOC-A.4.4-1, DOC-A.4.4-2, DOC-A.4.4-3,
*>    2014-GR-14.6.12.1.5-T14.28, 2014-GR-14.9.35.3-31,
*>    GR-14.6.13.1.6-T13.40]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.4, A.4.12]
*> source-format: free
*>---
      *> ISO §2023:14.9.39.4 GR31: "This statement shall not be executed during the execution of a SEARCH statement
      *> referring to the same table. If this rule is violated, the EC-FLOW-SEARCH exception condition is set to
      *> exist AND THE SET STATEMENT IS NOT EXECUTED." Table 13: Fatal, so the declarative runs and RESUME AT
      *> NEXT STATEMENT (§2023:14.9.33) keeps the run unit alive.
      *>
      *> The SET CAPACITY sits inside the SEARCH's own WHEN body, so it targets the table being searched. GR31
      *> names the lenient outcome outright, which is why checking-OFF returns having done nothing instead of
      *> terminating: the SET is simply not executed. CAP is displayed afterwards to prove exactly that — the
      *> capacity is unchanged whether or not the condition was raised. The check is on the VALUE, not on a
      *> DISPLAY of the register: an implicitly-defined CAPACITY register's picture is implementor-defined
      *> (§2023:13.18.38.3 SR30), so its rendering width is not a spec-derived expectation and must not be asserted.
      *>
      *> D2 is another table: "referring to the same table" does not hold for SET CAP2 in the same WHEN phrase, so it is
      *> executed and raises nothing. A compiler that refuses every SET of a capacity during a SEARCH prints HANDLED twice
      *> and CAP2-UNCHANGED.
      *>
      *> After the SEARCH the rule holds no more: SET CAP TO 4 is executed after a SEARCH that ended in its WHEN phrase,
      *> TO 2 after one that ended in AT END, TO 5 after one that a GO TO in the WHEN phrase left; each fails if the mark
      *> "this table is being searched" outlives the SEARCH. SET-P is performed by a WHEN phrase, so its SET is executed
      *> during the SEARCH although it does not stand in it: HANDLED once more and CAP still 4. That leg fails if
      *> the rule is applied to the text of the SEARCH statement only.
      >>TURN EC-FLOW-SEARCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECFLOWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D.
          05 E PIC 9(2) OCCURS DYNAMIC CAPACITY IN CAP FROM 1 TO 8
             INDEXED BY IX.
       01 D2.
          05 E2 PIC 9(2) OCCURS DYNAMIC CAPACITY IN CAP2 FROM 1 TO 8.
       01 I   PIC 9(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-SEARCH.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET CAP TO 3.
           SET CAP2 TO 3.
           MOVE 7 TO E (1).
           SET IX TO 1.
           SEARCH E
               WHEN E (1) = 7
                   SET CAP2 TO 5
                   SET CAP TO 6
           END-SEARCH.
           IF CAP = 3
               DISPLAY "CAP-UNCHANGED"
           ELSE
               DISPLAY "CAP-CHANGED"
           END-IF.
           IF CAP2 = 5
               DISPLAY "CAP2-CHANGED"
           ELSE
               DISPLAY "CAP2-UNCHANGED"
           END-IF.
           SET CAP TO 4.
           IF CAP = 4
               DISPLAY "SET-AFTER-WHEN"
           END-IF.
           SET IX TO 1.
           SEARCH E
               WHEN E (1) = 7
                   PERFORM SET-P
           END-SEARCH.
           IF CAP = 4
               DISPLAY "NOT-SET-BY-PERFORM"
           END-IF.
           SET IX TO 1.
           SEARCH E
               AT END CONTINUE
               WHEN E (1) = 8 CONTINUE
           END-SEARCH.
           SET CAP TO 2.
           IF CAP = 2
               DISPLAY "SET-AFTER-AT-END"
           END-IF.
           SET IX TO 1.
           SEARCH E
               WHEN E (1) = 7
                   GO TO OUT-P
           END-SEARCH.
           DISPLAY "NOT-LEFT".
       OUT-P.
           SET CAP TO 5.
           IF CAP = 5
               DISPLAY "SET-AFTER-GO-TO"
           END-IF.
           STOP RUN.
       SET-P.
           SET CAP TO 7.
