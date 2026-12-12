*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb259_commit_rollback_recursive
*> rules: [GR-14.9.7.4-1, GR-14.9.36.4-1]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB259, PB3338 - COMMIT and ROLLBACK under an active RECURSIVE runtime element with NO active APPLY
*> COMMIT clause.
*> ISO 14.9.7.4 GR1 and 14.9.36.4 GR1: "If this statement is executed when there is no active APPLY COMMIT clause,
*> then it has the same effect as a CONTINUE statement with no additional phrases."
*> GR1 is asked before GR2 (EC-FLOW-COMMIT / EC-FLOW-ROLLBACK under a recursive runtime element): with no clause
*> there is no transaction for the statement to act on, so it continues. PB259RSB is a non-recursive program called
*> while the RECURSIVE PB259REC is active (a COMMIT written IN a recursive source element is 14.9.7.3 SR1's
*> refusal, COBOL1690); under EC-ALL checking no condition is raised, so both EXCEPTION-STATUS reads are blank
*> and control returns normally. The same statements under an ACTIVE clause raise the conditions:
*> cases/14.9.7-COMMIT/pb3338_commit_rollback_under_recursive_element.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB259REC RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ST PIC X(31).
       PROCEDURE DIVISION.
           CALL 'PB259RSB'.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-ST.
           DISPLAY 'BACK ST=[' WS-ST ']'.
           STOP RUN.
       END PROGRAM PB259REC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB259RSB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ST2 PIC X(31).
       PROCEDURE DIVISION.
           COMMIT.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-ST2.
           DISPLAY 'COMMIT ST=[' WS-ST2 ']'.
           ROLLBACK.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-ST2.
           DISPLAY 'ROLLBACK ST=[' WS-ST2 ']'.
           GOBACK.
       END PROGRAM PB259RSB.
*>--- test
*> id: pb259_commit_rollback_under_sort
*> rules: [GR-14.9.7.4-1, GR-14.9.36.4-1]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB259, PB3338 - COMMIT and ROLLBACK under an active SORT with NO active APPLY COMMIT clause.
*> ISO 14.9.7.4 GR1 and 14.9.36.4 GR1: "If this statement is executed when there is no active APPLY COMMIT clause,
*> then it has the same effect as a CONTINUE statement with no additional phrases."
*> GR1 is asked before GR2 (EC-FLOW-COMMIT / EC-FLOW-ROLLBACK under a SORT or MERGE): with no clause there is no
*> transaction for the statement to act on, so it continues. HELPER lies outside both procedure ranges (the
*> static reach, a COMMIT written inside the procedures, is 14.9.7.3 SR2's refusal, COBOL1690) and is
*> PERFORMed from them while the SORT is active. Under EC-ALL checking no condition is raised, so
*> EXCEPTION-STATUS stays blank and the SORT completes in key order. The same statements under an ACTIVE clause
*> raise the conditions: unit:TransactionControlTests.Commit_and_rollback_under_an_active_sort_raise_ec_flow_or_change_nothing.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB259SRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO 'PB259SWK'.
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC X(31).
       01 WS-EOF PIC X VALUE 'N'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SF ON ASCENDING KEY SR
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN.
           DISPLAY 'SORTED'.
           STOP RUN.
       FEED.
           MOVE 'BBBB' TO SR.
           RELEASE SR.
           PERFORM HELPER.
           MOVE 'AAAA' TO SR.
           RELEASE SR.
       DRAIN.
           PERFORM HELPER.
           PERFORM UNTIL WS-EOF = 'Y'
               RETURN SF
                   AT END MOVE 'Y' TO WS-EOF
                   NOT AT END DISPLAY 'REC ' SR
               END-RETURN
           END-PERFORM.
       HELPER.
           COMMIT.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-ST.
           DISPLAY 'COMMIT ST=[' WS-ST ']'.
           ROLLBACK.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-ST.
           DISPLAY 'ROLLBACK ST=[' WS-ST ']'.
*>--- test
*> id: declined-ec-flow-commit-turn
*> rules: [GR-14.9.7.4-2]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB3338: EC-FLOW-COMMIT in the TURN compiler directive is ACCEPTED. The name was refused while the
*> commit and rollback facility was declined (Annex A.4.3 item 3, COBOL1710); the facility is now provided
*> for the keyed organizations and TransactionControl raises the condition (ISO 14.9.7.4 GR2), so the
*> directive enables a real check. The file keeps its id so the evidence that names it still resolves.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DCLECFT.
       PROCEDURE DIVISION.
       >>TURN EC-FLOW-COMMIT CHECKING ON
           DISPLAY "ACCEPTED".
           STOP RUN.
