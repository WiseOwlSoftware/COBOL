*>--- conformance-case
*> id: pb8005_move_variable_length_group_identified_once
*> rules: [GR-14.9.25.4-1, GR-14.9.25.4-9, GR-14.6.9.2-p4, GR-14.9.13.4-3,
*>    2014-GR-14.9.24.3-1, 2014-GR-14.9.12.3-3]
*> accept: {from: 2014}
*> requires: [A.4.4, A.4.5]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.25.4 GR1 (§2014:14.9.24.3 GR1): "If identifier-1 is reference-modified, subscripted, or is a function-identifier, the reference
*> modifier, subscript, or function-identifier is evaluated only once, immediately before data is moved to the first of the receiving operands", and
*> "The length of the data item referenced by identifier-1 is evaluated only once". The sending operand is a variable-length group.
*> 1. The first receiver holds the subscript, and the move changes it from 1 to 2: every receiver still takes occurrence 1, with its dynamic-length
*>    item; 2. the same with a dynamic-capacity table, whose capacity goes with it.
*> 3. A user function in the subscript of the first receiver changes the sending group after it was evaluated.
*> 4. A selection subject is "assigned the value" of the group "at the beginning of the execution of the EVALUATE statement" (§2023:14.9.13.4 GR3 a),
*>    before the function in the second subject changes it.
*> 5. The same with table elements of another description: "Correspondingly numbered elements are moved according to the rules of the MOVE statement"
*>    (§2023:14.6.9.2), so 1234 and 5678 of PIC 9(4) become 34 and 78 in PIC 99V99, aligned by decimal point, in both receivers.
*> Why it can fail: a compiler that identifies the sending group again for each receiver moves occurrence 2 to the second one; one
*> that holds the group in a copy whose table has no current capacity cannot move the elements of 5.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8005A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D1 EXTERNAL.
   02 N1 PIC 9.
   02 S1 PIC X DYNAMIC LENGTH LIMIT 20.
LINKAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION RETURNING R.
    MOVE 9 TO N1
    MOVE "changed" TO S1
    MOVE 1 TO R
    GOBACK.
END FUNCTION PB8005A.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8005B.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB8005A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SRC.
   02 E OCCURS 2.
      03 N PIC 9.
      03 S PIC X DYNAMIC LENGTH LIMIT 20.
01 D1 EXTERNAL.
   02 N1 PIC 9.
   02 S1 PIC X DYNAMIC LENGTH LIMIT 20.
01 D2.
   02 N2 PIC 9.
   02 S2 PIC X DYNAMIC LENGTH LIMIT 20.
01 TSRC.
   02 TE OCCURS 2.
      03 TN PIC 9.
      03 T PIC XX OCCURS DYNAMIC CAPACITY IN C0 TO 9.
01 T1.
   02 TN1 PIC 9.
   02 TT1 PIC XX OCCURS DYNAMIC CAPACITY IN C1 TO 9.
01 T2.
   02 TN2 PIC 9.
   02 TT2 PIC XX OCCURS DYNAMIC CAPACITY IN C2 TO 9.
01 NSRC.
   02 NE OCCURS 2.
      03 NN PIC 9.
      03 NT PIC 9(4) OCCURS DYNAMIC CAPACITY IN C3 TO 9.
01 V1.
   02 VN1 PIC 9.
   02 VT1 PIC 99V99 OCCURS DYNAMIC CAPACITY IN C4 TO 9.
01 V2.
   02 VN2 PIC 9.
   02 VT2 PIC 99V99 OCCURS DYNAMIC CAPACITY IN C5 TO 9.
01 TAB.
   02 TX OCCURS 2.
      03 NX PIC 9.
      03 SX PIC X DYNAMIC LENGTH LIMIT 20.
PROCEDURE DIVISION.
MAIN.
    MOVE 2 TO N(1) MOVE "one" TO S(1)
    MOVE 1 TO N(2) MOVE "second" TO S(2)
    MOVE 1 TO N1
    MOVE E(N1) TO D1 D2
    DISPLAY "1 " N1 S1 "! " N2 S2 "!"
    MOVE 2 TO TN(1) MOVE "aa" TO T(1 1) MOVE "ab" TO T(1 2)
    MOVE 1 TO TN(2) MOVE "ba" TO T(2 1) MOVE "bb" TO T(2 2) MOVE "bc" TO T(2 3)
    MOVE 1 TO TN1
    MOVE TE(TN1) TO T1 T2
    DISPLAY "2 " TN1 TT1(1) TT1(2) " " TN2 TT2(1) TT2(2)
    IF C1 = 2 AND C2 = 2 DISPLAY "2 CAPACITY 2" ELSE DISPLAY "2 OTHER CAPACITY" END-IF
    MOVE 3 TO N1 MOVE "before" TO S1
    MOVE D1 TO TX(PB8005A) D2
    DISPLAY "3 " NX(1) SX(1) "! " N2 S2 "! " N1 S1 "!"
    MOVE 3 TO N1 MOVE "before" TO S1
    MOVE 9 TO NX(1) MOVE "changed" TO SX(1)
    EVALUATE D1 ALSO PB8005A
        WHEN TX(1) ALSO 1 DISPLAY "4 CHANGED"
        WHEN D2 ALSO 1 DISPLAY "4 BEFORE"
        WHEN OTHER DISPLAY "4 OTHER"
    END-EVALUATE
    MOVE 2 TO NN(1) MOVE 1234 TO NT(1 1) MOVE 5678 TO NT(1 2)
    MOVE 1 TO NN(2) MOVE 1111 TO NT(2 1)
    MOVE 1 TO VN1
    MOVE NE(VN1) TO V1 V2
    IF VN1 = 2 AND C4 = 2 AND VT1(1) = 34 AND VT1(2) = 78 DISPLAY "5 FIRST CONVERTED" ELSE DISPLAY "5 FIRST WRONG" END-IF
    IF VN2 = 2 AND C5 = 2 AND VT2(1) = 34 AND VT2(2) = 78 DISPLAY "5 SECOND CONVERTED" ELSE DISPLAY "5 SECOND WRONG" END-IF
    STOP RUN.
END PROGRAM PB8005B.
