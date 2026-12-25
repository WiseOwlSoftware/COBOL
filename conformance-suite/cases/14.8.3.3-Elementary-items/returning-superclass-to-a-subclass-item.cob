*>--- conformance-case
*> id: returning-superclass-to-a-subclass-item
*> rules: [GR-14.8.3.3-1, 2014-SR-14.8.2.2-1, 2002-SR-14.7.2.2-1, 2002-GR-14.7-p1,
*>    2014-GR-14.8-p1]
*> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text states the rule among its general rules of conformance"}
*> control: pb1164_call_returning_set_rule
*> source-format: free
*>---
*> §2023:14.8.3.3 rule 1 (§2014:14.8.2.2, §2002:14.7.2.2): the conformance rules "are the same as if a SET
*> statement were performed in the activated runtime element with the returning item in the activated element as
*> the sending operand and the corresponding returning item in the activating element as the receiving operand."
*> The returning item is an object reference of AOKA and the receiving item one of its subclass AOKB, which a SET
*> statement does not accept. The program that has the statement is not called. Fails if the marked line is
*> accepted in silence.
IDENTIFICATION DIVISION.
CLASS-ID. AOKA INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
END CLASS AOKA.
IDENTIFICATION DIVISION.
CLASS-ID. AOKB INHERITS FROM AOKA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS AOKA.
END CLASS AOKB.
IDENTIFICATION DIVISION.
INTERFACE-ID. AOIA.
PROCEDURE DIVISION.
END INTERFACE AOIA.
IDENTIFICATION DIVISION.
INTERFACE-ID. AOIB.
PROCEDURE DIVISION.
END INTERFACE AOIB.
IDENTIFICATION DIVISION.
PROGRAM-ID. RSSIM.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM RSSIM.
IDENTIFICATION DIVISION.
PROGRAM-ID. RSSIC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS AOKA
    CLASS AOKB
    INTERFACE AOIA
    INTERFACE AOIB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A USAGE OBJECT REFERENCE AOKB.
PROCEDURE DIVISION.
P1.
    CALL "RSSIS" AS NESTED RETURNING A *> <<
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. RSSIS.
DATA DIVISION.
LINKAGE SECTION.
01 L USAGE OBJECT REFERENCE AOKA.
PROCEDURE DIVISION RETURNING L.
P1.
    DISPLAY "CALLED"
    GOBACK.
END PROGRAM RSSIS.
END PROGRAM RSSIC.
