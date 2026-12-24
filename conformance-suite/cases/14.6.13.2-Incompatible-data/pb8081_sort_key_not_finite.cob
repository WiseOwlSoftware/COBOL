*>--- conformance-case
*> id: pb8081_sort_key_not_finite
*> rules: [GR-14.6.13.2-3, GR-14.9.40.4-8, GR-14.9.40.4-19,
*>    GR-14.9.24.4-3, 2014-GR-14.6.12.2-3, 2014-GR-14.6.12.2-p2, 2014-GR-14.9.36.3-8,
*>    2014-GR-14.9.36.3-19, 2014-GR-14.9.23.3-3]
*> accept: {from: 2014}
*> requires: [A.3-17, A.4.11, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> A key data item of a standard floating-point usage that holds a NaN or an
*> infinity, compared by a table SORT, a file SORT and a MERGE with
*> EC-DATA-NOT-FINITE checked.
*>
*> "When a sending operand is described with a standard floating-point usage,
*> and the content of the sending operand would evaluate to true in an
*> infinity class condition or to true in a FLOAT-NOT-A-NUMBER class
*> condition, the EC-DATA-NOT-FINITE exception condition is set to exist"
*> (2014 14.6.12.2 GR3, 2023 14.6.13.2 GR3). A key is compared "according to
*> the rules for comparison of operands in a relation condition" (2014
*> 14.9.36.3 GR8 and GR19, 2023 14.9.40.4 GR8 and GR19; the MERGE 2014
*> 14.9.23.3 GR3, 2023 14.9.24.4 GR3) and none of the exceptions the rule
*> lists (a class condition, a sign condition, a MOVE between the same usages,
*> a VALIDATE statement) is a comparison. The condition is fatal; the
*> declarative resumes after the statement.
*>   L1: the relation condition itself, the control: CAUGHT.
*>   L2, L3: a table SORT, a NaN and an infinity: CAUGHT.
*>   L4, L5: a file SORT, a NaN and an infinity: CAUGHT.
*>   L6: a MERGE, a NaN: CAUGHT.
*>   L7: the NaN is a second key and the first keys differ: it is not
*>       referenced, so nothing is caught and the records come in order.
*>   L8: finite keys, in order by value: -2.5, 0.5, 3.
>>TURN EC-DATA-NOT-FINITE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8081B.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S ASSIGN TO "PB8081B.TMP".
    SELECT IN-1 ASSIGN TO "PB8081B1.DAT".
    SELECT IN-2 ASSIGN TO "PB8081B2.DAT".
DATA DIVISION.
FILE SECTION.
SD S.
01 SR.
   05 SK USAGE FLOAT-BINARY-64.
   05 SN PIC 9.
FD IN-1.
01 R1.
   05 K1 USAGE FLOAT-BINARY-64.
   05 N1 PIC 9.
FD IN-2.
01 R2.
   05 K2 USAGE FLOAT-BINARY-64.
   05 N2 PIC 9.
WORKING-STORAGE SECTION.
01 E PIC X.
01 SHOWN PIC X VALUE "N".
01 ODD USAGE FLOAT-BINARY-64.
01 TB.
   05 TE OCCURS 3.
      10 TK USAGE FLOAT-BINARY-64.
PROCEDURE DIVISION.
DECLARATIVES.
D-NF SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-NOT-FINITE.
D-NF-P.
    DISPLAY "  CAUGHT"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    SET CONTENT OF ODD TO FLOAT-NOT-A-NUMBER
    MOVE 2 TO TK (1)
    MOVE ODD TO TK (2)
    MOVE 1 TO TK (3)
    DISPLAY "L1 RELATION"
    IF TK (1) > TK (2) DISPLAY "  GT" ELSE DISPLAY "  LE" END-IF
    DISPLAY "L2 TABLE SORT, NAN"
    SORT TE ASCENDING KEY TK
    DISPLAY "L4 FILE SORT, NAN"
    SORT S ASCENDING KEY SK INPUT PROCEDURE IP OUTPUT PROCEDURE OP
    OPEN OUTPUT IN-1 IN-2
    MOVE 1 TO K1 MOVE 1 TO N1 WRITE R1
    MOVE ODD TO K2 MOVE 2 TO N2 WRITE R2
    CLOSE IN-1 IN-2
    DISPLAY "L6 MERGE, NAN"
    MERGE S ASCENDING KEY SK USING IN-1 IN-2 OUTPUT PROCEDURE OP
    MOVE "Y" TO SHOWN
    DISPLAY "L7 SECOND KEY NOT COMPARED"
    SORT S DESCENDING KEY SN ASCENDING KEY SK
       INPUT PROCEDURE IP OUTPUT PROCEDURE OP
    MOVE "N" TO SHOWN
    SET CONTENT OF ODD TO FLOAT-INFINITY
    MOVE 2 TO TK (1)
    MOVE ODD TO TK (2)
    MOVE 1 TO TK (3)
    DISPLAY "L3 TABLE SORT, INFINITY"
    SORT TE DESCENDING KEY TK
    DISPLAY "L5 FILE SORT, INFINITY"
    SORT S DESCENDING KEY SK INPUT PROCEDURE IP OUTPUT PROCEDURE OP
    MOVE "Y" TO SHOWN
    MOVE -2.5 TO ODD
    DISPLAY "L8 FINITE"
    SORT S ASCENDING KEY SK INPUT PROCEDURE IP OUTPUT PROCEDURE OP
    DISPLAY "END"
    STOP RUN.
IP SECTION.
IP-P.
    MOVE 3 TO SK MOVE 1 TO SN RELEASE SR
    MOVE ODD TO SK MOVE 2 TO SN RELEASE SR
    MOVE 0.5 TO SK MOVE 3 TO SN RELEASE SR.
OP SECTION.
OP-P.
    MOVE "N" TO E
    PERFORM UNTIL E = "Y"
       RETURN S AT END MOVE "Y" TO E
          NOT AT END
             IF SHOWN = "Y" DISPLAY "  " SN END-IF
       END-RETURN
    END-PERFORM.
