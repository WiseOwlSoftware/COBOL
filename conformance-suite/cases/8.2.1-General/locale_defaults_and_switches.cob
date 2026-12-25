*>--- conformance-case
*> id: locale_defaults_and_switches
*> rules: [GR-8.2.1-p4, GR-8.2.1-p5, GR-8.2.1-p6, GR-8.2.1-p7,
*>    GR-8.2.1-p9, 2014-GR-8.2-p5, 2014-GR-8.2-p6, 2014-GR-8.2-p7,
*>    2002-GR-8.2-p5, 2002-GR-8.2-p6, 2002-GR-8.2-p7, GR-14.9.39.4-22,
*>    GR-14.9.39.4-23, FMT-14.9.39.2, GR-14.9.39.1-p1, 2014-FMT-14.9.35.1, 2002-GR-14.8.35.3-20, 2014-GR-14.9.35.3-23,
*>    2002-GR-14.8.35.3-19, 2014-GR-14.9.35.3-22, SR-14.9.39.3-25,
*>    2014-SR-14.9.35.2-25, 2002-SR-14.8.35.2-24]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:8.2.1. The date of LOCALE-DATE shows which locale is current for LC_TIME; the harness promises that SUITE-LOCALE (L1) and
*> SUITE-OTHER-LC-TIME (L2) write it differently. The texts are the locales' own and are compared, never shown.
*>  START    p5: "At the time a run unit is activated, the current runtime locale is set to the user default locale": the date
*>           written first is the one written after SET LOCALE LC_ALL TO USER-DEFAULT, with L1 and L2 current in between.
*>  USER     p5, p6: SET LOCALE USER-DEFAULT TO L2 sets the user default and leaves the current locale L1; USER-DEFAULT as the
*>           sending operand then makes L2 current, for the category named only: LC_COLLATE TO USER-DEFAULT leaves the date. The
*>           same with L1 follows, so that neither is the user default that the run unit started with.
*>  SYSTEM   p4, p7: the system default is a locale of its own: it is the same before the user default is L2, while it is L2 and
*>           while it is L1, and those two write different dates. L2, then L1, is current just before the statement, so a statement
*>           without effect leaves two different dates, whatever locale the run unit started with. The statement switches "the
*>           specified locale categories": LC_COLLATE TO SYSTEM-DEFAULT leaves the date of L1 and then that of L2, and the system
*>           default can write only one of them.
*>  RETURN   p9: "A locale switch for any locale categories by an activated COBOL runtime module is utilized on return by the
*>           activating runtime module": a subprogram makes L2 current, and in the next call only sets the user default.
*>  NO USE   p5: the current locale "has effect only for compilation units using language features that reference a locale": the
*>           subprogram S23C8LDN uses none and writes $12.50 and ISTANBUL with L1 current and with other LC_MONETARY and LC_CTYPE.
*> Fails if a run unit starts with another locale than the user default, if a default is not a locale of its own, if setting the
*> user default changes the current locale, if a switch is undone on return, or if a unit without locales follows one.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8LDF.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE
    LOCALE L2 IS SUITE-OTHER-LC-TIME
    LOCALE LC IS SUITE-OTHER-LC-CTYPE
    LOCALE LM IS SUITE-OTHER-LC-MONETARY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC X(40).
01 D1 PIC X(40).
01 D2 PIC X(40).
01 D-START PIC X(40).
01 D-SYSTEM PIC X(40).
01 D-WITH-L2 PIC X(40).
01 D-WITH-L1 PIC X(40).
01 WHAT PIC X.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LOCALE-DATE("20021231") TO D-START
    MOVE FUNCTION LOCALE-DATE("20021231" L1) TO D1
    MOVE FUNCTION LOCALE-DATE("20021231" L2) TO D2
    IF D1 = D2 DISPLAY "THE LOCALES AGREE" ELSE DISPLAY "THE LOCALES DIFFER" END-IF
    SET LOCALE LC_ALL TO L1
    PERFORM GET-DATE
    IF D = D1 DISPLAY "L1 CURRENT" ELSE DISPLAY "L1 NOT CURRENT" END-IF
    SET LOCALE LC_ALL TO L2
    PERFORM GET-DATE
    IF D = D2 DISPLAY "L2 CURRENT" ELSE DISPLAY "L2 NOT CURRENT" END-IF
    SET LOCALE LC_ALL TO USER-DEFAULT
    PERFORM GET-DATE
    IF D = D-START DISPLAY "START: THE USER DEFAULT" ELSE DISPLAY "START: ANOTHER LOCALE" END-IF

    SET LOCALE LC_ALL TO L2
    SET LOCALE LC_ALL TO SYSTEM-DEFAULT
    PERFORM GET-DATE
    MOVE D TO D-SYSTEM

    SET LOCALE LC_ALL TO L1
    SET LOCALE USER-DEFAULT TO L2
    PERFORM GET-DATE
    IF D = D1 DISPLAY "USER: CURRENT UNCHANGED" ELSE DISPLAY "USER: CURRENT CHANGED" END-IF
    SET LOCALE LC_COLLATE TO USER-DEFAULT
    PERFORM GET-DATE
    IF D = D1 DISPLAY "USER: OTHER CATEGORY" ELSE DISPLAY "USER: EVERY CATEGORY" END-IF
    SET LOCALE LC_TIME TO USER-DEFAULT
    PERFORM GET-DATE
    IF D = D2 DISPLAY "USER: L2" ELSE DISPLAY "USER: NOT L2" END-IF
    SET LOCALE USER-DEFAULT TO L1
    SET LOCALE LC_TIME TO USER-DEFAULT
    PERFORM GET-DATE
    IF D = D1 DISPLAY "USER: L1" ELSE DISPLAY "USER: NOT L1" END-IF
    SET LOCALE USER-DEFAULT TO L2

    SET LOCALE LC_TIME TO L1
    SET LOCALE LC_TIME TO SYSTEM-DEFAULT
    PERFORM GET-DATE
    MOVE D TO D-WITH-L2
    SET LOCALE USER-DEFAULT TO L1
    SET LOCALE LC_TIME TO L2
    SET LOCALE LC_TIME TO SYSTEM-DEFAULT
    PERFORM GET-DATE
    MOVE D TO D-WITH-L1
    IF D-SYSTEM = D-WITH-L2 AND D-SYSTEM = D-WITH-L1
        DISPLAY "SYSTEM: ITS OWN"
    ELSE
        DISPLAY "SYSTEM: FOLLOWS THE USER DEFAULT"
    END-IF
    SET LOCALE LC_TIME TO L1
    SET LOCALE LC_COLLATE TO SYSTEM-DEFAULT
    PERFORM GET-DATE
    MOVE D TO D-WITH-L1
    SET LOCALE LC_TIME TO L2
    SET LOCALE LC_COLLATE TO SYSTEM-DEFAULT
    PERFORM GET-DATE
    MOVE D TO D-WITH-L2
    IF D-WITH-L1 = D1 AND D-WITH-L2 = D2
        DISPLAY "SYSTEM: OTHER CATEGORY"
    ELSE
        DISPLAY "SYSTEM: EVERY CATEGORY"
    END-IF

    SET LOCALE LC_ALL TO L1
    MOVE "C" TO WHAT
    CALL "S23C8LDS" USING WHAT
    PERFORM GET-DATE
    IF D = D2 DISPLAY "RETURN: SWITCHED" ELSE DISPLAY "RETURN: SWITCH LOST" END-IF
    SET LOCALE LC_ALL TO L1
    MOVE "U" TO WHAT
    CALL "S23C8LDS" USING WHAT
    PERFORM GET-DATE
    IF D = D1 DISPLAY "RETURN: NOT SWITCHED" ELSE DISPLAY "RETURN: USER DEFAULT TAKEN" END-IF

    SET LOCALE LC_ALL TO L1
    CALL "S23C8LDN"
    SET LOCALE LC_MONETARY TO LM
    SET LOCALE LC_CTYPE TO LC
    CALL "S23C8LDN"
    STOP RUN.
GET-DATE.
    MOVE FUNCTION LOCALE-DATE("20021231") TO D.
END PROGRAM S23C8LDF.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8LDS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L2 IS SUITE-OTHER-LC-TIME.
DATA DIVISION.
LINKAGE SECTION.
01 WHAT PIC X.
PROCEDURE DIVISION USING WHAT.
MAIN-P.
    IF WHAT = "C" SET LOCALE LC_TIME TO L2 ELSE SET LOCALE USER-DEFAULT TO L2 END-IF
    GOBACK.
END PROGRAM S23C8LDS.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8LDN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 M PIC $Z9.99.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 12.50 TO M
    DISPLAY "NO USE: " M " " FUNCTION UPPER-CASE("istanbul")
    GOBACK.
END PROGRAM S23C8LDN.
