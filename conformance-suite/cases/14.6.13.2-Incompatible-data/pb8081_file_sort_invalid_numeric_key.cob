*>--- conformance-case
*> id: pb8081_file_sort_invalid_numeric_key
*> rules: [GR-14.6.13.2-2, GR-14.9.40.4-8, GR-14.9.40.4-19,
*>    GR-14.9.24.4-3, 2014-GR-14.6.12.2-2, 2014-GR-14.6.12.2-p2, 2014-GR-14.9.36.3-8,
*>    2014-GR-14.9.36.3-19, 2014-GR-14.9.23.3-3, 2002-GR-14.5.12.2-1, 2002-GR-14.5.12.2-p2,
*>    2002-GR-14.8.36.3-7, 2002-GR-14.8.36.3-18, 2002-GR-14.8.23.3-3]
*> accept: {from: 2002}
*> requires: [A.4.11, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> A numeric key data item whose content is not numeric, compared by a file
*> SORT, a MERGE and a table SORT with EC-DATA-INCOMPATIBLE checked.
*>
*> The keys "are compared according to the rules for comparison of operands
*> in a relation condition" (2002 14.8.36.3 GR7, 2014 14.9.36.3 GR8, 2023
*> 14.9.40.4 GR8; the MERGE 2002 14.8.23.3 GR3, 2014 14.9.23.3 GR3, 2023
*> 14.9.24.4 GR3), and an operand is a sending operand "if its contents
*> prior to the execution of a statement may be used by the execution of the
*> statement" (2002 14.5.7, 2014 and 2023 14.6.7). When the content of a
*> numeric sending operand "is referenced during the execution of a
*> statement" and would evaluate to false in a numeric class condition, "an
*> EC-DATA-INCOMPATIBLE exception condition is set to exist" (2002 14.5.12.2
*> GR1, 2014 14.6.12.2 GR2, 2023 14.6.13.2 GR2). The condition is fatal, so
*> the statement is abandoned; the declarative resumes after it. The records
*> are not displayed there: the results are undefined.
*>
*> "If the content of a sending operand is not referenced by a given
*> execution of a statement, any incompatible data in that operand is not
*> detected": a lower key is compared only where every higher key is equal
*> (GR8 c, GR19 c), and one record is compared with nothing.
*>   L1: the relation condition itself, the control: CAUGHT.
*>   L2: a file SORT on that key: CAUGHT.
*>   L3: a signed key with a separate sign, the sign missing: CAUGHT.
*>   L4: a MERGE of two files on that key: CAUGHT.
*>   L5: the second key is invalid in every record and the first keys all
*>       differ: nothing is caught and the records come in order.
*>   L6: the same with two equal first keys: CAUGHT.
*>   L7: one record, its key invalid: nothing is caught.
*>   L8: the same positions as an alphanumeric key: nothing is caught.
*>   L9: a table of 40 elements, first keys distinct, second keys invalid:
*>       nothing is caught and the elements come in order.
*>   L10: the same with two equal first keys: CAUGHT.
>>TURN EC-DATA-INCOMPATIBLE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8081A.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S ASSIGN TO "PB8081A.TMP".
    SELECT IN-1 ASSIGN TO "PB8081A1.DAT".
    SELECT IN-2 ASSIGN TO "PB8081A2.DAT".
DATA DIVISION.
FILE SECTION.
SD S.
01 SR.
   05 K1 PIC 9(2).
   05 K2 PIC 9(2).
   05 K3 PIC S9(2) SIGN IS LEADING SEPARATE.
01 SRX PIC X(7).
01 SRA.
   05 A1 PIC X(2).
   05 PIC X(5).
FD IN-1.
01 R1 PIC X(7).
FD IN-2.
01 R2 PIC X(7).
WORKING-STORAGE SECTION.
01 E PIC X VALUE "N".
01 I PIC 9(2).
01 SHOWN PIC X VALUE "Y".
01 GN.
   05 N1 PIC 9(2).
01 NX REDEFINES GN PIC X(2).
01 TBL.
   05 TE OCCURS 40.
      10 T1 PIC 9(2).
      10 T2 PIC 9(2).
      10 T2X REDEFINES T2 PIC X(2).
01 BAD-ORDER PIC 9(2) VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
D-INC SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
D-INC-P.
    DISPLAY "  CAUGHT"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    MOVE "A1" TO NX
    DISPLAY "L1 RELATION"
    IF N1 > 12 DISPLAY "  GT" ELSE DISPLAY "  LE" END-IF
    MOVE "N" TO SHOWN
    DISPLAY "L2 FILE SORT"
    SORT S ASCENDING KEY K1 INPUT PROCEDURE IP-2 OUTPUT PROCEDURE OP
    DISPLAY "L3 SEPARATE SIGN"
    SORT S DESCENDING KEY K3 INPUT PROCEDURE IP-3 OUTPUT PROCEDURE OP
    OPEN OUTPUT IN-1 IN-2
    MOVE "1000+01" TO R1 WRITE R1
    MOVE "3000+01" TO R1 WRITE R1
    MOVE "2 00+01" TO R2 WRITE R2
    CLOSE IN-1 IN-2
    DISPLAY "L4 MERGE"
    MERGE S ASCENDING KEY K1 USING IN-1 IN-2 OUTPUT PROCEDURE OP
    MOVE "Y" TO SHOWN
    DISPLAY "L5 SECOND KEY NOT COMPARED"
    SORT S ASCENDING KEY K1 K2 INPUT PROCEDURE IP-5 OUTPUT PROCEDURE OP
    MOVE "N" TO SHOWN
    DISPLAY "L6 SECOND KEY COMPARED"
    SORT S ASCENDING KEY K1 K2 INPUT PROCEDURE IP-6 OUTPUT PROCEDURE OP
    MOVE "Y" TO SHOWN
    DISPLAY "L7 ONE RECORD"
    SORT S ASCENDING KEY K1 INPUT PROCEDURE IP-7 OUTPUT PROCEDURE OP
    DISPLAY "L8 ALPHANUMERIC KEY"
    SORT S DESCENDING KEY A1 INPUT PROCEDURE IP-8 OUTPUT PROCEDURE OP
    PERFORM FILL-TABLE
    DISPLAY "L9 TABLE, SECOND KEY NOT COMPARED"
    SORT TE ASCENDING KEY T1 T2
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 40
       IF T1 (I) NOT = I ADD 1 TO BAD-ORDER END-IF
    END-PERFORM
    DISPLAY "  OUT OF PLACE " BAD-ORDER
    PERFORM FILL-TABLE
    MOVE 7 TO T1 (30)
    MOVE 7 TO T1 (3)
    DISPLAY "L10 TABLE, SECOND KEY COMPARED"
    SORT TE ASCENDING KEY T1 T2
    DISPLAY "END"
    STOP RUN.
FILL-TABLE.
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 40
       COMPUTE T1 (I) = 41 - I
       MOVE "X9" TO T2X (I)
    END-PERFORM.
IP-2 SECTION.
IP-2-P.
    MOVE "1200+01" TO SRX RELEASE SRX
    MOVE "A100+01" TO SRX RELEASE SRX
    MOVE "1100+01" TO SRX RELEASE SRX.
IP-3 SECTION.
IP-3-P.
    MOVE "1200+01" TO SRX RELEASE SRX
    MOVE "1200001" TO SRX RELEASE SRX.
IP-5 SECTION.
IP-5-P.
    MOVE "30X1+01" TO SRX RELEASE SRX
    MOVE "10X2+01" TO SRX RELEASE SRX
    MOVE "20X3+01" TO SRX RELEASE SRX.
IP-6 SECTION.
IP-6-P.
    MOVE "30X1+01" TO SRX RELEASE SRX
    MOVE "10X2+01" TO SRX RELEASE SRX
    MOVE "3003+01" TO SRX RELEASE SRX.
IP-7 SECTION.
IP-7-P.
    MOVE "A100+01" TO SRX RELEASE SRX.
IP-8 SECTION.
IP-8-P.
    MOVE "1200+01" TO SRX RELEASE SRX
    MOVE "2 00+01" TO SRX RELEASE SRX.
OP SECTION.
OP-P.
    MOVE "N" TO E
    PERFORM UNTIL E = "Y"
       RETURN S AT END MOVE "Y" TO E
          NOT AT END
             IF SHOWN = "Y" DISPLAY "  " SRX END-IF
       END-RETURN
    END-PERFORM.
