*>--- conformance-case
*> id: locale_incompatible_alphanumeric_characters
*> rules: [GR-8.8.4.2.7-p7, 2014-GR-8.8.4.1.1.6.2-p4,
*>    2002-GR-8.8.4.1.1.6.2-p4, 2014-GR-8.8.4.1.1.6-p2,
*>    2002-GR-8.8.4.1.1.6-p2, GR-14.6.13.1.6-T13.65,
*>    2014-GR-14.6.12.1.5-T14.49, 2002-GR-14.5.12.1.5-T14.39,
*>    GR-8.8.4.2.7-p2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.9, A.4.12]
*> source-format: free
*>---
*> §2014:8.8.4.1.1.6.2 p4: "If the locale does not define a collating sequence for all characters of the operands, the
*> EC-LOCALE-INCOMPATIBLE exception condition is set to exist" (§2023:8.8.4.2.7 p7 and §2002:8.8.4.1.1.6.2 p4
*> likewise). Which characters a locale covers is its own, but the rule names all characters of both operands, so
*> whether the condition exists depends on nothing else: not on which operand holds a character, not on its position,
*> not on a difference found before it.
*> LP is a locale that, as the harness promises, orders A and B and does not order at least one of the characters CHAR
*> gives. ORDERED: no condition exists for A and B. EXISTS: the program compares each character of the alphanumeric set
*> with itself, and for one of them the condition exists. CONSISTENT: it compares that character and each 37th one with
*> itself, which tells whether LP orders it, then as the first operand, as the second operand and after a first
*> character that is unequal; the condition has to exist, or not, alike. Not shown, because it is the locale's: which
*> characters raise the condition.
*> A space is left out, since trailing spaces are no part of the comparison. ALNCHAR gives the characters and ends at
*> the exception condition EC-ARGUMENT-FUNCTION, the end of the set; it is a program of its own because it has no
*> locale. locale_incompatible_depends_on_the_characters shows the same rule for national operands.
*> Fails if EC-LOCALE-INCOMPATIBLE never exists, if it exists for every comparison, or if it depends on the place of a
*> character.
>>TURN EC-LOCALE-INCOMPATIBLE EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCINCA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS ALN-LOC.
SPECIAL-NAMES.
    ALPHABET ALN-LOC FOR ALPHANUMERIC IS LOCALE LP
    LOCALE LP IS SUITE-PARTIAL-LC-COLLATE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P PIC X(2).
01 Q PIC X(2).
01 C PIC X.
01 N PIC 9(9) VALUE 1.
01 PLACE PIC 9(9) VALUE 1.
01 RAISED PIC 9.
01 EXPECTED PIC 9.
01 BAD PIC 9(9) VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-LOCALE-INCOMPATIBLE.
D1-P.
    MOVE 1 TO RAISED
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    MOVE "AB" TO P Q
    PERFORM CMP
    IF RAISED = 0 DISPLAY "ORDERED" ELSE DISPLAY "A AND B NOT ORDERED" END-IF
    PERFORM UNTIL PLACE = 0 OR RAISED = 1
        MOVE N TO PLACE
        CALL "ALNCHAR" USING PLACE C
        MOVE C TO P Q
        PERFORM CMP
        ADD 1 TO N
    END-PERFORM
    IF RAISED = 1 DISPLAY "EXISTS" PERFORM ONE-CHAR ELSE DISPLAY "NEVER EXISTS" END-IF
    MOVE 1 TO N PLACE
    PERFORM UNTIL PLACE = 0
        MOVE N TO PLACE
        CALL "ALNCHAR" USING PLACE C
        IF PLACE > 0 PERFORM ONE-CHAR END-IF
        ADD 37 TO N
    END-PERFORM
    IF N > 38 AND BAD = 0 DISPLAY "CONSISTENT" ELSE DISPLAY "INCONSISTENT" END-IF
    STOP RUN.
ONE-CHAR.
    MOVE C TO P Q
    PERFORM CMP
    MOVE RAISED TO EXPECTED
    MOVE C TO P MOVE "BA" TO Q
    PERFORM CHK
    MOVE "BA" TO P MOVE C TO Q
    PERFORM CHK
    MOVE "BB" TO P STRING "A" C DELIMITED BY SIZE INTO Q
    PERFORM CHK
    STRING "B" C DELIMITED BY SIZE INTO P MOVE "AB" TO Q
    PERFORM CHK.
CHK.
    PERFORM CMP
    IF RAISED NOT = EXPECTED ADD 1 TO BAD END-IF.
CMP.
    MOVE 0 TO RAISED
    IF P = Q CONTINUE END-IF
    CONTINUE.
END PROGRAM LOCINCA.
IDENTIFICATION DIVISION.
PROGRAM-ID. ALNCHAR.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9(9).
01 C PIC X.
PROCEDURE DIVISION USING R C.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
D1-P.
    MOVE 0 TO R
    EXIT PROGRAM.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    MOVE FUNCTION CHAR (R) TO C
    IF C = SPACE MOVE "B" TO C END-IF
    EXIT PROGRAM.
END PROGRAM ALNCHAR.
