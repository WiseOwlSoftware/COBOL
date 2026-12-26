*>--- conformance-case
*> id: pb9851_description_wider_than_storage
*> rules: [GR-13.18.5.4-4]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> The address of a based item is what the EC-BOUND-PTR rule judges:
*> "If the subject of the entry is referenced while its address is not
*> NULL and not a valid address of storage, the EC-BOUND-PTR exception
*> condition is set to exist" (§2023:13.18.5.4 GR4). The based items
*> below are described wider than the ten or twelve characters at their
*> address, which is a valid one, and each statement of the first part
*> references characters of that storage only.
*> DERIVATION. S is abcdefghij. B(1:4) is abcd, B(N:4) with N 3 is cdef.
*> XY into B(2:2) gives aXYdefghij. G lies at the third character: G1 is
*> Ydef, G2(1) gh, and q into G2(2) makes ij into q and a space. V has a
*> count of 03 and then 3 current occurrences: V is 03uvw, also as a
*> sending operand, and its other occurrences are not referenced. The
*> called program receives the based item BY REFERENCE, reads its first
*> four characters and stores into the fourth.
*> In the second part the whole of B, one hundred characters, and G2(3),
*> which begins after the last character, are references that no storage
*> holds: the condition exists, the declarative runs, and the receiving
*> item keeps its content.
*> WHY IT CAN FAIL. A test of the whole width of the description ends
*> the run at the first DISPLAY; no test at all shows characters that
*> are no storage in the second part.
PROGRAM-ID. PB9851.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 3.
01 S PIC X(10) VALUE "abcdefghij".
01 T PIC X(12) VALUE "03uvwxyz....".
01 W PIC X(5) VALUE "-----".
01 B PIC X(100) BASED.
01 G BASED.
   05 G1 PIC X(4).
   05 G2 PIC X(2) OCCURS 50.
01 V BASED.
   05 VN PIC 99.
   05 VT PIC X OCCURS 1 TO 90 DEPENDING ON VN.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-PTR.
D1P.
    DISPLAY "CONDITION " FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
P1.
    SET ADDRESS OF B TO ADDRESS OF S.
    DISPLAY "1 " B(1:4).
    DISPLAY "2 " B(N:4).
    MOVE "XY" TO B(2:2).
    DISPLAY "3 " S.
    SET ADDRESS OF G TO ADDRESS OF S(3:1).
    DISPLAY "4 " G1 " " G2(1).
    MOVE "q" TO G2(2).
    DISPLAY "5 " S ".".
    SET ADDRESS OF V TO ADDRESS OF T.
    DISPLAY "6 " V.
    MOVE V TO W.
    DISPLAY "7 " W " " VT(3).
    CALL "SUB9851" AS NESTED USING B.
    DISPLAY "9 " S ".".
>>TURN EC-BOUND-PTR CHECKING ON
    MOVE B TO W.
    DISPLAY "10 " W.
    MOVE G2(3) TO W.
    DISPLAY "11 " W.
    MOVE "zz" TO G2(3).
    DISPLAY "12 " S ".".
    STOP RUN.
PROGRAM-ID. SUB9851.
DATA DIVISION.
LINKAGE SECTION.
01 L.
   05 L1 PIC X(4).
   05 L2 PIC X(96).
PROCEDURE DIVISION USING L.
Q1.
    DISPLAY "8 " L1.
    MOVE "!" TO L1(4:1).
    GOBACK.
END PROGRAM SUB9851.
END PROGRAM PB9851.
