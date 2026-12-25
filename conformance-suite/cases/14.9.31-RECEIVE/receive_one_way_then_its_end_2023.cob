*>--- conformance-case
*> id: receive_one_way_then_its_end_2023
*> rules: [GR-14.9.31.4-4, GR-14.9.31.4-5]
*> accept: {from: 2023}
*> requires: [A.3-4, A.3-46]
*> source-format: free
*>---
*> §2023:14.9.31.4 GR4: "If the execution of the RECEIVE statement is successful, the ON EXCEPTION phrase, if specified, is ignored
*> and control is transferred to the end of the RECEIVE statement, or, if the NOT ON EXCEPTION phrase is specified to
*> imperative-statement-2." GR5: if it is unsuccessful, control goes to the ON EXCEPTION phrase; without one, to the WHEN phrase
*> of an exception-checking PERFORM statement that names the condition, else to an applicable USE declarative; and then "to the
*> end of the RECEIVE statement".
*> No requestor sends a message, so a statement is unsuccessful, or it is successful after its second has passed (GR2); which of
*> the two is the implementor's. In each case exactly one of the places it can go to is executed, and the program goes on.
*> ONLY, the first RECEIVE of the program, has the ON EXCEPTION phrase alone. The phrase is executed after an exception and not
*> after success: when it is executed, FUNCTION EXCEPTION-STATUS gives the name of the condition, not spaces.
*> BOTH has the two phrases, WHEN is in a PERFORM statement with a WHEN phrase, USE has the declarative alone.
*> Fails if the ON EXCEPTION phrase is executed after a successful RECEIVE without the NOT ON EXCEPTION phrase.
*> Fails if a statement executes two of the places or none, if the declarative runs beside a phrase, or if control does not come
*> back to the end of the statement.
>>TURN EC-MCS CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. RECVWAYS23.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 RT USAGE MESSAGE-TAG.
01 BUF PIC X(8).
01 LEN PIC 9(4).
01 GOOD PIC 9 VALUE 0.
01 BAD PIC 9 VALUE 0.
01 DECL PIC 9 VALUE 0.
01 LEG PIC X(4).
PROCEDURE DIVISION.
DECLARATIVES.
D-M SECTION.
    USE AFTER EXCEPTION CONDITION EC-MCS.
D-M-P.
    ADD 1 TO DECL.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    SET RT TO NULL
    RECEIVE FROM RT GIVING BUF LEN CONTINUE AFTER 1 SECONDS
        ON EXCEPTION ADD 1 TO BAD
    END-RECEIVE
    IF DECL NOT = 0 OR (BAD = 1 AND FUNCTION EXCEPTION-STATUS = SPACES)
        DISPLAY "ONLY WRONG"
    ELSE DISPLAY "ONLY ONE WAY" END-IF
    MOVE 0 TO GOOD BAD DECL
    MOVE "BOTH" TO LEG
    SET RT TO NULL
    RECEIVE FROM RT GIVING BUF LEN CONTINUE AFTER 1 SECONDS
        ON EXCEPTION ADD 1 TO BAD
        NOT ON EXCEPTION ADD 1 TO GOOD
    END-RECEIVE
    IF DECL NOT = 0 DISPLAY "DECLARATIVE BESIDE A PHRASE" END-IF
    PERFORM SHOW-P
    MOVE "WHEN" TO LEG
    SET RT TO NULL
    PERFORM
        RECEIVE FROM RT GIVING BUF LEN CONTINUE AFTER 1 SECONDS
            NOT ON EXCEPTION ADD 1 TO GOOD
        END-RECEIVE
    WHEN EC-MCS
        ADD 1 TO BAD
    END-PERFORM
    IF DECL NOT = 0 DISPLAY "DECLARATIVE BESIDE A WHEN PHRASE" END-IF
    PERFORM SHOW-P
    MOVE "USE" TO LEG
    SET RT TO NULL
    RECEIVE FROM RT GIVING BUF LEN CONTINUE AFTER 1 SECONDS
        NOT ON EXCEPTION ADD 1 TO GOOD
    END-RECEIVE
    PERFORM SHOW-P
    STOP RUN.
SHOW-P.
    IF GOOD + BAD + DECL = 1 DISPLAY LEG " ONE WAY" ELSE DISPLAY LEG " WRONG" END-IF
    MOVE 0 TO GOOD BAD DECL.
