*>--- conformance-case
*> id: returning_items_by_kind_2023
*> rules: [GR-14.8.3.1-p3, SR-14.8.3.3-p1, GR-14.8.3.3-L3.4]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.8.3.1: "The rules for conformance between the sending operand and the receiving operand depend on whether at least
*> one of the operands is an alphanumeric group item or both operands are elementary items. NOTE A bit group or national
*> group is treated as an elementary item."
*>   G an alphanumeric group receives from an elementary item, and E an elementary item from a group: the group rule asks
*>     for the same length alone, and the PICTURE clauses of the group's items do not matter.
*>   N a national group of three characters receives from an elementary national item of three: as elementary items they
*>     match (§2023:14.8.3.3), where an alphanumeric group would refuse an item of category national.
*>   O an object reference from an object reference: "If either of the operands is an object reference, the corresponding item
*>     shall be an object reference".
*>   A "If the receiving operand is described with the ANY LENGTH clause, the sending operand shall also be described with the
*>     ANY LENGTH clause": both are, and the sending one has the length of the receiving one, four and then two characters.
*> Fails if the compiler refuses one of the pairs, or if a value does not come back whole.
IDENTIFICATION DIVISION.
CLASS-ID. RIK23K INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. SPEAK.
PROCEDURE DIVISION.
    DISPLAY "O OBJECT OF RIK23K".
END METHOD SPEAK.
END OBJECT.
END CLASS RIK23K.
IDENTIFICATION DIVISION.
PROGRAM-ID. RIK23.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS RIK23K.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 G-D PIC 9(3).
   05 G-X PIC X(2).
01 E PIC X(5).
01 N GROUP-USAGE NATIONAL.
   05 N-1 PIC N(1).
   05 N-2 PIC N(2).
01 O USAGE OBJECT REFERENCE RIK23K.
01 A4 PIC X(4).
01 A2 PIC X(2).
PROCEDURE DIVISION.
MAIN-P.
    CALL "RIK23E" AS NESTED RETURNING G
    DISPLAY "G " G
    CALL "RIK23G" AS NESTED RETURNING E
    DISPLAY "E " E
    CALL "RIK23N" AS NESTED RETURNING N
    IF N-1 = N"p" AND N-2 = N"qr" DISPLAY "N WHOLE" ELSE DISPLAY "N WRONG" END-IF
    SET O TO NULL
    CALL "RIK23O" AS NESTED RETURNING O
    INVOKE O "SPEAK"
    CALL "RIK23A" AS NESTED USING A4
    DISPLAY "A " A4
    CALL "RIK23A" AS NESTED USING A2
    DISPLAY "A " A2
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. RIK23E.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(5).
PROCEDURE DIVISION RETURNING L.
    MOVE "123ab" TO L
    GOBACK.
END PROGRAM RIK23E.
IDENTIFICATION DIVISION.
PROGRAM-ID. RIK23G.
DATA DIVISION.
LINKAGE SECTION.
01 L.
   05 L-X PIC X(1).
   05 L-D PIC 9(4).
PROCEDURE DIVISION RETURNING L.
    MOVE "z" TO L-X
    MOVE 9876 TO L-D
    GOBACK.
END PROGRAM RIK23G.
IDENTIFICATION DIVISION.
PROGRAM-ID. RIK23N.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC N(3).
PROCEDURE DIVISION RETURNING L.
    MOVE N"pqr" TO L
    GOBACK.
END PROGRAM RIK23N.
IDENTIFICATION DIVISION.
PROGRAM-ID. RIK23O.
DATA DIVISION.
LINKAGE SECTION.
01 L USAGE OBJECT REFERENCE RIK23K.
PROCEDURE DIVISION RETURNING L.
    INVOKE RIK23K "NEW" RETURNING L
    GOBACK.
END PROGRAM RIK23O.
IDENTIFICATION DIVISION.
PROGRAM-ID. RIK23A.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X ANY LENGTH.
PROCEDURE DIVISION USING L.
    CALL "RIK23AR" AS NESTED RETURNING L
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. RIK23AR.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X ANY LENGTH.
PROCEDURE DIVISION RETURNING R.
    IF FUNCTION LENGTH (R) = 4 MOVE "four" TO R ELSE MOVE "2x" TO R END-IF
    GOBACK.
END PROGRAM RIK23AR.
END PROGRAM RIK23A.
END PROGRAM RIK23.
