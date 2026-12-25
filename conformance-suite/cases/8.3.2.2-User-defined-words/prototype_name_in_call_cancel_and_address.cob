*>--- conformance-case
*> id: prototype_name_in_call_cancel_and_address
*> rules: [GR-8.3.2.2-L5.1, 2014-GR-8.3.1.1.1-L5.1, 2002-GR-8.3.1.1.1-L5.1, GR-8.3.2.2-L2.1, SR-8.3.2.2-p13,
*>    2002-SR-8.3.1.1.1-p13, 2002-GR-8.3.1.1.1.21-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.3.2.2, §2014:8.3.1.1.1 and §2002:8.3.1.1.1: "Externalized names shall be referenced in a source element only" in the
*> AS phrase of a repository entry (item 1) and, for a program, in CALL, CANCEL and a program-address-identifier (items 3 to 5). The
*> program S24PCNT is externalized as S24PCX. The first unit knows it by the prototype-name COUNTER, whose REPOSITORY entry gives that
*> externalized name in its AS phrase.
*>  CALL     COUNTER activates the program, which counts its activations.
*>  CANCEL   COUNTER puts it into its initial state again: the count starts at 1.
*>  ADDRESS  ADDRESS OF PROGRAM COUNTER and ADDRESS OF PROGRAM "S24PCX" are one address, and a CALL through it goes on counting.
*> Fails if one of the three looks for a program by the prototype-name.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24PCNT AS "S24PCX" IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 N PIC 9.
PROCEDURE DIVISION USING N.
END PROGRAM S24PCNT.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24PCMN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM COUNTER AS "S24PCX".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9.
01 NE PIC Z.
01 P USAGE PROGRAM-POINTER.
01 Q USAGE PROGRAM-POINTER.
PROCEDURE DIVISION.
MAIN-P.
    CALL COUNTER USING N
    CALL COUNTER USING N
    MOVE N TO NE
    DISPLAY "CALL    " NE
    CANCEL COUNTER
    CALL COUNTER USING N
    MOVE N TO NE
    DISPLAY "CANCEL  " NE
    SET P TO ADDRESS OF PROGRAM COUNTER
    SET Q TO ADDRESS OF PROGRAM "S24PCX"
    IF P = Q DISPLAY "ONE ADDRESS" ELSE DISPLAY "TWO ADDRESSES" END-IF
    CALL P USING N
    MOVE N TO NE
    DISPLAY "ADDRESS " NE
    STOP RUN.
END PROGRAM S24PCMN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24PCNT AS "S24PCX".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C PIC 9 VALUE 0.
LINKAGE SECTION.
01 N PIC 9.
PROCEDURE DIVISION USING N.
MAIN-P.
    ADD 1 TO C
    MOVE C TO N
    GOBACK.
END PROGRAM S24PCNT.
