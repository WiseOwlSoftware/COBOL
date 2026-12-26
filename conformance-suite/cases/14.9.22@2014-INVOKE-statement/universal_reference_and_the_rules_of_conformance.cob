*>--- conformance-case
*> id: universal_reference_and_the_rules_of_conformance
*> rules: [GR-14.9.23.4-7, 2014-GR-14.9.22.3-7, 2002-GR-14.8.22.3-7, 2002-GR-14.7-p2, 2014-GR-14.8-p2,
*>    GR-14.8.1-p2, SR-14.9.23.3-5,
*>    2002-GR-14.5.12.1.5-T14.51,
*>    2014-GR-14.6.12.1.5-T14.62,
*>    GR-14.6.13.1.6-T13.87,
*>    2002-SR-14.8.22.2-5, 2014-SR-14.9.22.2-5]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2014:14.9.22.3 GR7 c) (§2002:14.8.22.3 GR7 c), §2023:14.9.23.4 GR7 c)): with a universal object reference and a COBOL method,
*> "neither a formal parameter nor the returning item in the invoked method shall be described with the ANY LENGTH clause, and the
*> rules for conformance specified in 14.8, Conformance for parameters and returning items, apply. If a violation of these rules is
*> detected, the EC-OO-UNIVERSAL exception condition is set to exist if checking for it is enabled in both the invoked method and the
*> activating runtime element, and execution continues as specified in general rule 7f": the declarative is executed.
*> The checking is on for the whole compilation group. The declarative resumes at the next statement.
*>  SAME    the RETURNING item and the returning item of the method have one description: the method runs and gives 77.
*>  LONGER  a RETURNING item PIC 9(6) for a returning item PIC 9(4). A MOVE between the two is allowed, so the method is found
*>          (§2014:9.3.6 item 7), but §2014:14.8.2.2 requires the same PICTURE clause: the condition, and the method does not run.
*>  ANYLEN  the returning item is ANY LENGTH: the condition, and the method does not run.
*>  ANYPAR  the formal parameter is ANY LENGTH: the condition, and the method does not run.
*> No method is activated in the last three, so their items keep their values.
*> Fails if the method runs with an item that does not conform, or if the condition does not reach the declarative.
>>TURN EC-OO-UNIVERSAL CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. S24UNM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS S24UNC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE.
01 C USAGE OBJECT REFERENCE S24UNC.
01 FOUR PIC 9(4) VALUE 12.
01 SIX PIC 9(6) VALUE 34.
01 E4 PIC Z(3)9.
01 E6 PIC Z(5)9.
01 TEXT-6 PIC X(6) VALUE "ABCDEF".
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-OO-UNIVERSAL.
H-P.
    DISPLAY "EC-OO-UNIVERSAL"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    INVOKE S24UNC "NEW" RETURNING C
    SET O TO C
    DISPLAY "SAME"
    INVOKE O "TAKE" RETURNING FOUR
    MOVE FOUR TO E4
    DISPLAY "FOUR IS " E4
    DISPLAY "LONGER"
    INVOKE O "TAKE" RETURNING SIX
    MOVE SIX TO E6
    DISPLAY "SIX IS " E6
    DISPLAY "ANYLEN"
    INVOKE O "TAKE-ANY" RETURNING TEXT-6
    DISPLAY "TEXT-6 IS " TEXT-6
    DISPLAY "ANYPAR"
    INVOKE O "TAKE-PARAMETER" USING TEXT-6
    DISPLAY "TEXT-6 IS " TEXT-6
    DISPLAY "END"
    STOP RUN.
END PROGRAM S24UNM.
IDENTIFICATION DIVISION.
CLASS-ID. S24UNC INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. TAKE.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC 9(4).
PROCEDURE DIVISION RETURNING L.
    DISPLAY "METHOD TAKE"
    MOVE 77 TO L.
END METHOD TAKE.
METHOD-ID. TAKE-ANY.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X ANY LENGTH.
PROCEDURE DIVISION RETURNING L.
    DISPLAY "METHOD TAKE-ANY"
    MOVE "XYZ" TO L.
END METHOD TAKE-ANY.
IDENTIFICATION DIVISION.
METHOD-ID. TAKE-PARAMETER.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X ANY LENGTH.
PROCEDURE DIVISION USING L.
    DISPLAY "METHOD TAKE-PARAMETER"
    MOVE "XYZ" TO L.
END METHOD TAKE-PARAMETER.
END OBJECT.
END CLASS S24UNC.
