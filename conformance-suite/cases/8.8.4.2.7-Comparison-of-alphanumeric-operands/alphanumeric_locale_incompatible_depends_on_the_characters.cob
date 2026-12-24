*>--- conformance-case
*> id: alphanumeric_locale_incompatible_depends_on_the_characters
*> rules: [GR-8.8.4.2.7-p7]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.9, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.8.4.2.7 p7: "If the locale does not define a collating sequence for all characters of the operands, the
*> EC-LOCALE-INCOMPATIBLE exception condition is set to exist." Which characters a locale covers is its own, but
*> the rule names all characters of both operands, so whether the condition exists depends on nothing else: not on
*> which operand holds a character, not on its position, not on a difference found before it.
*> The program compares the alphanumeric character that corresponds to each 37th character of the national set with
*> itself, which tells whether the locale covers it. Then it compares the character as the first operand, as the
*> second operand, and after a first character that is unequal: the condition has to exist, or not, alike. (Each
*> comparison but the first holds an "A" and a "B": with one of them outside the locale the condition exists each
*> time.) A locale that covers every character passes too. Not shown, because it is the locale's: that any given
*> character raises the condition.
*> A space is left out, since trailing spaces are no part of the comparison (p4). C8BACH gives the characters:
*> FUNCTION DISPLAY-OF returns the alphanumeric character that corresponds to a national one, or a substitution
*> character (§2023:15.26.4), and any of these serves. It is a program of its own because it has no locale.
*> Fails if the condition is set for a character in one operand and not in the other, in the first position and not
*> in the second, or only up to the first unequal character.
>>TURN EC-LOCALE-INCOMPATIBLE EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. C8BALOC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS A-LOC.
SPECIAL-NAMES.
    ALPHABET A-LOC FOR ALPHANUMERIC IS LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 P PIC X(2).
01 Q PIC X(2).
01 C PIC X.
01 N PIC 9(9) VALUE 1.
01 PLACE PIC 9(9) VALUE 1.
01 RAISED PIC 9.
01 A-B-RAISED PIC 9.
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
    MOVE RAISED TO A-B-RAISED
    PERFORM UNTIL PLACE = 0
        MOVE N TO PLACE
        CALL "C8BACH" USING PLACE C
        IF PLACE > 0 PERFORM ONE-CHAR END-IF
        ADD 37 TO N
    END-PERFORM
    IF N > 38 AND BAD = 0 DISPLAY "CONSISTENT" ELSE DISPLAY "INCONSISTENT" END-IF
    STOP RUN.
ONE-CHAR.
    MOVE C TO P Q
    PERFORM CMP
    MOVE RAISED TO EXPECTED
    IF A-B-RAISED = 1 MOVE 1 TO EXPECTED END-IF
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
END PROGRAM C8BALOC.
IDENTIFICATION DIVISION.
PROGRAM-ID. C8BACH.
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
    GOBACK.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    MOVE FUNCTION DISPLAY-OF (FUNCTION CHAR-NATIONAL (R)) TO C
    IF C = SPACE MOVE "B" TO C END-IF
    GOBACK.
END PROGRAM C8BACH.
