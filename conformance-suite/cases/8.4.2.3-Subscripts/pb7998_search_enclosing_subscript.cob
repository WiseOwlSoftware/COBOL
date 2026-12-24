*>--- conformance-case
*> id: pb7998_search_enclosing_subscript
*> rules: [GR-8.4.2.3.4-2, SR-14.9.37.3-3]
*> accept: {from: 2023}
*> requires: [A.4.4, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.4.2.3.4 GR2: "If the value of the subscript is not a positive integer or is less than one or is greater than the highest
*> permissible occurrence number, the EC-BOUND-SUBSCRIPT exception condition is set to exist." §2023:14.9.37.3 SR3 admits the
*> enclosing table's subscript on identifier-1; K = 5 of a table of 3. The dynamic-capacity table's leg is the control.
>>TURN EC-BOUND CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. SRCHSUB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K PIC 9 VALUE 5.
01 T.
   02 R OCCURS 3 TIMES.
      03 E PIC 9 OCCURS 4 TIMES ASCENDING KEY IS E INDEXED BY I.
01 D.
   02 DR OCCURS 3 TIMES.
      03 DX PIC 9 OCCURS DYNAMIC CAPACITY IN DC FROM 2 TO 9
         INDEXED BY DI.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND.
P1. DISPLAY "USE " FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
M.
    MOVE "123412341234" TO T. MOVE 3 TO DX(1 1).
    DISPLAY "DYNAMIC". SET DI TO 1.
    SEARCH DX(K) AT END DISPLAY "BAD" WHEN DX(1 DI) = 3
        DISPLAY "BAD" END-SEARCH.
    DISPLAY "SERIAL". SET I TO 1.
    SEARCH E(K) AT END DISPLAY "BAD" WHEN E(1 I) = 3 DISPLAY "BAD"
    END-SEARCH.
    DISPLAY "ALL".
    SEARCH ALL E(K) AT END DISPLAY "BAD" WHEN E(1 I) = 3
        DISPLAY "BAD" END-SEARCH.
    STOP RUN.
