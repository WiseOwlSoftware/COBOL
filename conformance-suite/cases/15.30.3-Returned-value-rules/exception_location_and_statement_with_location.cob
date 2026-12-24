*>--- conformance-case
*> id: exception_location_and_statement_with_location
*> rules: [RV-15.30.3-2, RV-15.6-T21.24, RV-15.6-T21.25,
*>    RV-15.30.1-p1, RV-15.30.1-p2, FMT-15.30.2, RV-15.31.1-p1,
*>    RV-15.31.1-p2, FMT-15.31.2, RV-15.31.3-2, RV-15.6-T21.26,
*>    RV-15.32.1-p1, RV-15.32.1-p2, FMT-15.32.2, RV-15.32.3-2,
*>    RV-15.32.3-3]
*> accept: {from: 2023}
*> requires: [A.4.12, A.3-46]
*> source-format: free
*>---
*> The TURN directives specify LOCATION, so §2023:15.30.3 RV2, 15.31.3
*> RV2 and 15.32.3 RV2 apply. The location is the name of the runtime
*> element, a semicolon and a space; the procedure-name, a semicolon
*> and a space; and an identifier of the source line, which is the
*> implementor's and which the program tests for its presence only.
*> Loc-None has no procedure-name; Only-Para is a paragraph in no
*> section; Only-Sect is a section without paragraph; Start-Up is a
*> paragraph of Upper-S. The names keep the case they are written in.
*> The exception that Loc-Prop propagates is located in Loc-Prop. With
*> no exception the location is one space. NATIONAL-OF takes no
*> national argument and DISPLAY-OF no other, which shows the types.
*> EXCEPTION-STATEMENT gives the name of the statement in Table 12, in
*> capitals though the source writes raise in small letters, in 63
*> characters: RAISE, GOBACK, MOVE, and GO TO for a statement written
*> without its optional word TO.
*> Fails if a name changes its case, if a part or its separator is left
*> out, or if a name is the word written instead of that of the table.
>>TURN EC-USER EC-BOUND-SUBSCRIPT CHECKING ON WITH LOCATION
IDENTIFICATION DIVISION.
PROGRAM-ID. Loc-Main.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
  05 EL PIC 9 OCCURS 3 VALUE 1.
01 I PIC 9 VALUE 7.
01 R PIC 9.
01 PART PIC 99.
01 STM PIC X(63).
01 LOC PIC X(80).
01 LOCN PIC X(80).
01 NAT PIC N(63).
01 LE PIC Z9.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
H-P.
    MOVE FUNCTION EXCEPTION-STATEMENT TO STM
    EVALUATE STM
        WHEN "MOVE" DISPLAY "STATEMENT MOVE"
        WHEN "GO TO" DISPLAY "STATEMENT GO TO"
        WHEN OTHER DISPLAY "STATEMENT WRONG"
    END-EVALUATE
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
Upper-S SECTION.
Start-Up.
    raise exception ec-user-a.
    MOVE 31 TO PART.
    PERFORM SHOW-IT.
    CALL "Loc-None".
    MOVE 12 TO PART.
    PERFORM SHOW-IT.
    CALL "Loc-Para".
    MOVE 21 TO PART.
    PERFORM SHOW-IT.
    CALL "Loc-Sect".
    MOVE 21 TO PART.
    PERFORM SHOW-IT.
    CALL "Loc-Prop".
    MOVE 21 TO PART.
    PERFORM SHOW-IT.
    MOVE EL (I) TO R.
    GO LAST-P LAST-P DEPENDING ON EL (I).
    MOVE FUNCTION NATIONAL-OF(FUNCTION EXCEPTION-STATEMENT) TO NAT.
    IF NAT = FUNCTION NATIONAL-OF("GO TO")
        DISPLAY "STATEMENT TAKEN AS ALPHANUMERIC"
    ELSE
        DISPLAY "STATEMENT WRONG"
    END-IF.
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-STATEMENT) TO LE.
    DISPLAY "LENGTH OF STATEMENT " LE.
    SET LAST EXCEPTION TO OFF.
    MOVE FUNCTION EXCEPTION-LOCATION TO LOC.
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-LOCATION-N) TO LOCN.
    IF LOC = SPACES AND LOCN = SPACES
        DISPLAY "NO EXCEPTION, SPACES"
    ELSE
        DISPLAY "NO EXCEPTION, OTHER"
    END-IF.
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION) TO LE.
    DISPLAY "LENGTH   " LE.
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION-N) TO LE.
    DISPLAY "LENGTH N " LE.
LAST-P.
    STOP RUN.
SHOW-IT.
    MOVE FUNCTION EXCEPTION-LOCATION TO LOC.
    MOVE FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-LOCATION-N) TO LOCN.
    DISPLAY "LOCATION   [" LOC (1:PART) "]".
    DISPLAY "LOCATION-N [" LOCN (1:PART) "]".
    IF FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION) > PART
            AND FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION-N) > PART
        DISPLAY "A LINE FOLLOWS"
    ELSE
        DISPLAY "NO LINE FOLLOWS"
    END-IF.
    MOVE FUNCTION NATIONAL-OF(FUNCTION EXCEPTION-LOCATION) TO NAT.
    MOVE FUNCTION DISPLAY-OF(NAT) TO LOCN.
    IF LOCN (1:PART) NOT = LOC (1:PART)
        DISPLAY "LOCATION TAKEN AS ALPHANUMERIC WRONG"
    END-IF.
    MOVE FUNCTION EXCEPTION-STATEMENT TO STM.
    EVALUATE STM
        WHEN "RAISE" DISPLAY "STATEMENT RAISE"
        WHEN "GOBACK" DISPLAY "STATEMENT GOBACK"
        WHEN OTHER DISPLAY "STATEMENT WRONG"
    END-EVALUATE.
END PROGRAM Loc-Main.
IDENTIFICATION DIVISION.
PROGRAM-ID. Loc-None.
PROCEDURE DIVISION.
    RAISE EXCEPTION EC-USER-B.
END PROGRAM Loc-None.
IDENTIFICATION DIVISION.
PROGRAM-ID. Loc-Para.
PROCEDURE DIVISION.
Only-Para.
    RAISE EXCEPTION EC-USER-C.
END PROGRAM Loc-Para.
IDENTIFICATION DIVISION.
PROGRAM-ID. Loc-Sect.
PROCEDURE DIVISION.
Only-Sect SECTION.
    RAISE EXCEPTION EC-USER-D.
END PROGRAM Loc-Sect.
IDENTIFICATION DIVISION.
PROGRAM-ID. Loc-Prop.
PROCEDURE DIVISION RAISING EC-USER-E.
Back-Para.
    GOBACK RAISING EXCEPTION EC-USER-E.
END PROGRAM Loc-Prop.
