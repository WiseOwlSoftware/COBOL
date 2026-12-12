*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1144-dyn-element-move-illegal
*> rules: [GR-14.6.9.2-2]
*> portable: unverified
*>---
*> kb/Work PB1144 - ISO 14.6.9.2: the corresponding table elements of a variable-length group MOVE (14.9.25.4
*> GR9) "are moved according to the rules of the MOVE statement specified in 14.9.25". ST (PIC 9(4)) and RT
*> (PIC A(4)) match under 8.5.1.12.3 - four bytes each - but a numeric sending operand does not move to an
*> alphabetic receiver (14.9.25.3 SR10, Table 16), so the element MOVE the group MOVE implies is invalid and
*> COBOL0819 names it at the MOVE. (The positive half is conformance-suite/cases/14.6.9.2-Moving-a-table/pb1144_dyn_move_elements.)
IDENTIFICATION DIVISION.
PROGRAM-ID. N1144EL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 GS.
   05 SH PIC X(2) VALUE "HH".
   05 ST PIC 9(4) OCCURS DYNAMIC CAPACITY IN CA FROM 1.
01 GR.
   05 QH PIC X(2).
   05 RT PIC A(4) OCCURS DYNAMIC CAPACITY IN CR FROM 1.
PROCEDURE DIVISION.
    MOVE GS TO GR
    STOP RUN.
*>--- test
*> id: pb1144_dyn_move_elements
*> rules: [GR-14.6.9.2-2]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1144 leg 2 - the corresponding table ELEMENTS of a variable-length group MOVE (ISO
      *> 14.9.25.4 GR9) are moved by the elementary MOVE rules, not as character images: 14.6.9.2,
      *> "Correspondingly numbered elements are moved according to the rules of the MOVE statement
      *> specified in 14.9.25, MOVE statement". 8.5.1.12.3 matches two tables when "the byte length of
      *> their elements is equal and their elements are compatible", so any pair of equal byte length
      *> that 14.9.25.3 admits is converted.
      *> A: 9(4) 1234 / 5678 into 99V99, dynamic and fixed receivers - "the data is aligned by decimal
      *>    point and is transferred to the receiving digits with zero fill or truncation on either end"
      *>    (14.6.8.2 4)): 34.00 / 78.00, displayed 3400 7800 (as character images they read 12.34/56.78).
      *> B: one MOVE to two receivers. S9(4) -12 into 9(4): "the absolute value of the sending value is
      *>    used" (14.9.25.4 GR6 d)2.b.) -> 0012; 9(6) into ZZ,ZZ9 is edited; 9(4) into X(4) moves the
      *>    digits. The dynamic receivers take the sender's capacity (RT raised to its FROM 3 minimum);
      *>    the fixed FR keeps its own counts: "superfluous elements are not moved" (14.6.9.2 1)) - FT(1)
      *>    only - and "all the remaining elements of the receiving table are space filled" (14.6.9.2 2)).
      *> C: a FIXED sender into a dynamic receiver (14.6.9.1 treats the fixed table as one of capacity 2):
      *>    99V99 12.34 / 56.78 into 9(4) -> 0012 0056.
      *> D: the implicit MOVEs of WRITE ... FROM (14.9.51.4) and READ ... INTO (14.9.30.4) are MOVEs too:
      *>    9(4) into the record's 99V99 -> 3400 7800; the record back into an identically described
      *>    9(2)V9(2) table (no conversion to do) -> 3400 7800, and into 9(4) -> 0034 0078.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1144-DYN-MOVE-ELEMENTS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB1144EL.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC.
          05 XH PIC X(2).
          05 XR PIC 99V99 OCCURS 2 TIMES.
       WORKING-STORAGE SECTION.
       01 GS.
          05 SH PIC X(2) VALUE "HH".
          05 ST PIC 9(4) OCCURS DYNAMIC CAPACITY IN CA FROM 2.
       01 GR.
          05 QH PIC X(2).
          05 RT PIC 99V99 OCCURS DYNAMIC CAPACITY IN CR FROM 1.
       01 FR.
          05 FH PIC X(2).
          05 FT PIC 99V99 OCCURS 2 TIMES.
       01 G2.
          05 H2 PIC X(2) VALUE "H2".
          05 S2 PIC S9(4) OCCURS DYNAMIC CAPACITY IN C2 FROM 1.
          05 U2 PIC 9(6) OCCURS DYNAMIC CAPACITY IN CU2 FROM 1.
          05 X2 PIC 9(4) OCCURS DYNAMIC CAPACITY IN CX2 FROM 1.
       01 GR2.
          05 HR2 PIC X(2).
          05 SR2 PIC 9(4) OCCURS DYNAMIC CAPACITY IN CS3 FROM 3.
          05 UR2 PIC ZZ,ZZ9 OCCURS DYNAMIC CAPACITY IN CU3 FROM 1.
          05 XR2 PIC X(4) OCCURS DYNAMIC CAPACITY IN CX3 FROM 1.
       01 FR2.
          05 HF2 PIC X(2).
          05 SF2 PIC 9(4) OCCURS 1 TIMES.
          05 UF2 PIC ZZ,ZZ9 OCCURS 3 TIMES.
          05 XF2 PIC X(4) OCCURS 2 TIMES.
       01 FS.
          05 HS PIC X(2) VALUE "FS".
          05 TS PIC 99V99 OCCURS 2 TIMES.
       01 DR.
          05 HD PIC X(2).
          05 TD PIC 9(4) OCCURS DYNAMIC CAPACITY IN CD.
       01 GI.
          05 HI PIC X(2).
          05 TI PIC 9(2)V9(2) OCCURS DYNAMIC CAPACITY IN CI.
       01 GJ.
          05 HJ PIC X(2).
          05 TJ PIC 9(4) OCCURS DYNAMIC CAPACITY IN CJ.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1234 TO ST (1).
           MOVE 5678 TO ST (2).
           MOVE GS TO GR.
           DISPLAY "A1=" CR " " RT (1) " " RT (2).
           MOVE GS TO FR.
           DISPLAY "A2=" FT (1) " " FT (2).
           MOVE -12 TO S2 (1).
           MOVE 34 TO S2 (2).
           MOVE 1234 TO U2 (1).
           MOVE 98765 TO U2 (2).
           MOVE 42 TO X2 (1).
           MOVE G2 TO GR2 FR2.
           DISPLAY "B1=" CS3 " " SR2 (1) " " SR2 (2).
           DISPLAY "B2=" CU3 " [" UR2 (1) "][" UR2 (2) "]".
           DISPLAY "B3=" CX3 " [" XR2 (1) "]".
           DISPLAY "B4=" SF2 (1) " [" UF2 (1) "][" UF2 (2) "]["
               UF2 (3) "]".
           DISPLAY "B5=[" XF2 (1) "][" XF2 (2) "]".
           MOVE 12.34 TO TS (1).
           MOVE 56.78 TO TS (2).
           MOVE FS TO DR.
           DISPLAY "C=" CD " " TD (1) " " TD (2).
           OPEN OUTPUT F.
           WRITE REC FROM GS.
           CLOSE F.
           OPEN INPUT F.
           READ F INTO GI.
           DISPLAY "D1=" XR (1) " " XR (2).
           DISPLAY "D2=" CI " " TI (1) " " TI (2).
           CLOSE F.
           OPEN INPUT F.
           READ F INTO GJ.
           DISPLAY "D3=" CJ " " TJ (1) " " TJ (2).
           CLOSE F.
           GOBACK.
END PROGRAM PB1144-DYN-MOVE-ELEMENTS.
*>--- test
*> id: pb1939_dyn_numeric_element_spaces
*> rules: [GR-14.6.9.2-2]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1939 - a NUMERIC element of a dynamic-capacity table holds the SPACES a MOVE leaves in it.
      *> ISO 14.6.9.2 2): "If the receiving table is a dynamic-capacity table specifying a minimum capacity
      *>   that is higher than its current capacity, further elements are created and filled with spaces
      *>   until the current capacity of the table is equal to its minimum capacity."
      *> ISO 14.6.9.4: "... the current capacity of the dynamic table is unaffected, and each element of the
      *>   dynamic table is space-filled."  (cite.py --check 14.6.9.2 / 14.6.9.4 -> OK)
      *> A native value carrier holds a number, so the element used to read back 0000 where it holds spaces.
      *> A: a 1-element sender into a receiver with FROM 3 (14.9.25.4 GR9 a, 14.6.9.2): element 1 is moved by
      *>    the elementary MOVE rules (S9(4) 12 -> 0012); elements 2 and 3 are created and space filled.
      *> B: a SHORTER fixed group into the same receiver (14.9.25.4 GR9 b, 8.5.1.12.2 "treated as if it
      *>    corresponds to a space-filled fixed-length table"): the capacity stays 3 and every element,
      *>    which held 0007, is space filled (14.6.9.4).
      *> C: the same excess-part fill over a table of GROUP elements: each numeric member holds spaces.
      *> D: a group ELEMENT as a whole MOVE receiver (14.9.25.4 GR4, "without consideration for the
      *>    individual elementary or group items"): MOVE SPACES TO DTE (1) leaves spaces in its numeric member.
      *> E: the space-filled element is still a numeric item for a later numeric store: 9 + 1 -> 0010.
      *>
      *>   A=H2 0000000003 [0012][    ][    ]
      *>   B=G3 0000000003 [    ][    ][    ]
      *>   C=G3 0000000002 [   ][   ]
      *>   D=[   ][  ]
      *>   E=[0010]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1939DYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G2.
          05 H2 PIC X(2) VALUE "H2".
          05 S2 PIC S9(4) OCCURS DYNAMIC CAPACITY IN C2 FROM 1.
       01 GR2.
          05 HR2 PIC X(2).
          05 SR2 PIC 9(4) OCCURS DYNAMIC CAPACITY IN CS3 FROM 3.
       01 G3.
          05 H3 PIC X(2) VALUE "G3".
       01 GD.
          05 HD PIC X(2).
          05 DT OCCURS DYNAMIC CAPACITY IN CD FROM 2.
             10 DX PIC 9(3).
             10 DY PIC X(2).
       01 GE.
          05 DTE OCCURS DYNAMIC CAPACITY IN CE FROM 1.
             10 EX PIC 9(3).
             10 EY PIC X(2).
       PROCEDURE DIVISION.
           MOVE 12 TO S2 (1).
           MOVE G2 TO GR2.
           DISPLAY "A=" HR2 " " CS3 " [" SR2 (1) "][" SR2 (2) "]["
               SR2 (3) "]".
           MOVE 7 TO SR2 (1) SR2 (2) SR2 (3).
           MOVE G3 TO GR2.
           DISPLAY "B=" HR2 " " CS3 " [" SR2 (1) "][" SR2 (2) "]["
               SR2 (3) "]".
           MOVE 5 TO DX (1) DX (2).
           MOVE G3 TO GD.
           DISPLAY "C=" HD " " CD " [" DX (1) "][" DX (2) "]".
           MOVE 5 TO EX (1).
           MOVE "AB" TO EY (1).
           MOVE SPACES TO DTE (1).
           DISPLAY "D=[" EX (1) "][" EY (1) "]".
           MOVE 9 TO SR2 (2).
           ADD 1 TO SR2 (2).
           DISPLAY "E=[" SR2 (2) "]".
           GOBACK.
       END PROGRAM PB1939DYN.
*>--- test
*> id: pb393_move_varlen_table
*> rules: [GR-14.6.9.2-2, GR-14.9.25.4-9]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB393. ISO 1989:2023 14.9.25.4 GR9a's table half - "Where two tables correspond, as specified
      *> in 8.5.1.12.2, Positional correspondence, the table in the sending group is moved to the corresponding
      *> table in the receiving group, as specified in 14.6.9.2, Moving a table" - in BOTH directions, because
      *> 8.5.1.12.1 admits a FIXED group as the other operand ("only one of the operands may be a
      *> variable-length group") and 8.5.1.12.3 says how: a corresponding table that is not dynamic-capacity
      *> "is treated as though it were a dynamic-capacity table whose capacity is ... its fixed number of
      *> occurrences", the same conversion 14.6.9.1 states for the operation itself.
      *>
      *> D= dynamic-to-dynamic. 14.6.9.2: "The operation recreates or overwrites the receiving table with a
      *>    copy of the sending table" - the receiving table's capacity becomes the sender's 2, whatever its
      *>    own FROM 1 seed was, so CB=2 and both elements arrive.
      *> F= dynamic-to-FIXED. 14.6.9.2 rule 2: "If the sending table has a lower current capacity than the
      *>    receiving table, all the remaining elements of the receiving table are space filled" - the sender
      *>    holds 2 elements, the receiving fixed table has 3, so FX-T(3) is spaces.
      *> R= FIXED-to-dynamic. The fixed table is a dynamic-capacity table of capacity 3 by 8.5.1.12.3, and
      *>    "recreates or overwrites the receiving table with a copy of the sending table" makes the receiving
      *>    dynamic table's capacity 3.
      *> X= the EXCESS PART. SFIX is a FIXED group with no table at all, and 8.5.1.12.2's last sentence
      *>    admits the pair anyway: "where the relative byte position of a dynamic capacity table in the
      *>    longer group is beyond the last character of the shorter group, the dynamic capacity table is
      *>    treated as if it corresponds to a space-filled fixed-length table". 14.9.25.4 GR9b step 2 then
      *>    sends RV-T to 14.6.9.4: "the current capacity of the dynamic table is unaffected, and each
      *>    element of the dynamic table is space-filled" - so the capacity stays 2 and both elements are
      *>    spaces. It is NOT recreated at capacity zero, which is what 14.6.9.2 would do for a sender that
      *>    really carried an empty table; the two cases are the same zero-length component and are told
      *>    apart by whether one was carried at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB393MVDYNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EA PIC ZZ9.
       01 GS.
          05 SH PIC X(2) VALUE "HH".
          05 ST PIC X(3) OCCURS DYNAMIC CAPACITY IN CA FROM 2.
       01 GD.
          05 DH PIC X(2).
          05 DT PIC X(3) OCCURS DYNAMIC CAPACITY IN CB FROM 1.
       01 FXG.
          05 FX-H PIC X(2).
          05 FX-T PIC X(3) OCCURS 3 TIMES.
       01 GE.
          05 EH PIC X(2).
          05 ET PIC X(3) OCCURS DYNAMIC CAPACITY IN CE FROM 1.
       01 SFIX.
          05 SF-A PIC X(2) VALUE "PQ".
       01 RVAR.
          05 RV-A PIC X(2).
          05 RV-T PIC X(3) OCCURS DYNAMIC CAPACITY IN RV-C FROM 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AAA" TO ST (1).
           MOVE "BBB" TO ST (2).
           MOVE GS TO GD.
           MOVE CB TO EA.
           DISPLAY "D=[" DH "]" EA "[" DT (1) "][" DT (2) "]".
           MOVE GS TO FXG.
           DISPLAY "F=[" FX-H "][" FX-T (1) "][" FX-T (2) "][" FX-T (3)
               "]".
           MOVE FXG TO GE.
           MOVE CE TO EA.
           DISPLAY "R=[" EH "]" EA "[" ET (1) "][" ET (3) "]".
           MOVE "111" TO RV-T (1).
           MOVE "222" TO RV-T (2).
           MOVE SFIX TO RVAR.
           MOVE RV-C TO EA.
           DISPLAY "X=[" RV-A "]" EA "[" RV-T (1) "][" RV-T (2) "]".
           GOBACK.
END PROGRAM PB393MVDYNT.
