*>--- conformance-case
*> id: address_of_a_commit_argument_changed
*> rules: [GR-12.4.6.3.4-6, GR-14.6.13.1.6-T13.31, SR-12.4.6.3.3-3]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-46, A.4.3, A.4.12]
*> source-format: free
*>---
*> §2023:12.4.6.3.4 GR6: "If an attempt is made to change the address of a data item containing a data-item subject to
*> an APPLY COMMIT clause, the EC-FLOW-APPLY-COMMIT exception condition is set to exist. The ability to detect this is
*> processor dependent." The case is that of its NOTE 1: a program with no APPLY COMMIT clause passes a data item to a
*> program whose clause names the linkage item, and then changes the address.
*> The based group G holds the argument G-ARG. The declarative notes the condition, which is fatal, and RESUME goes on
*> with the next statement.
*>   BEFORE  SET ADDRESS OF G before the CALL: no clause is active yet, so no condition.
*>   SET     SET ADDRESS OF G after the CALL: G contains the item of the clause, which stays active (GR5), so the condition.
*>   ALLOCATE  gives G the address of new storage (§2023:14.9.3.4 GR4b): the condition.
*>   OTHER   the based item H holds no item of the clause: no condition.
*> Fails if the condition is not set to exist for SET or for ALLOCATE, or if it is for BEFORE or OTHER.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23CADDR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SEEN PIC X(3) VALUE "NO".
01 W1.
    05 W1-A PIC X(4) VALUE "AAAA".
    05 W1-B PIC X(4) VALUE "BBBB".
01 W2.
    05 W2-A PIC X(4) VALUE "CCCC".
    05 W2-B PIC X(4) VALUE "DDDD".
01 G BASED.
    05 G-FIRST PIC X(4).
    05 G-ARG PIC X(4).
01 H PIC X(8) BASED.
PROCEDURE DIVISION.
DECLARATIVES.
CHANGED SECTION.
    USE AFTER EXCEPTION CONDITION EC-FLOW-APPLY-COMMIT.
CHANGED-P.
    MOVE "YES" TO SEEN
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    >>TURN EC-FLOW-APPLY-COMMIT CHECKING ON
    SET ADDRESS OF G TO ADDRESS OF W1.
    SET ADDRESS OF G TO ADDRESS OF W2.
    DISPLAY "BEFORE " SEEN.
    CALL "S23CADDS" USING G-ARG.
    MOVE "NO" TO SEEN.
    SET ADDRESS OF G TO ADDRESS OF W1.
    DISPLAY "SET " SEEN.
    MOVE "NO" TO SEEN.
    ALLOCATE G.
    DISPLAY "ALLOCATE " SEEN.
    MOVE "NO" TO SEEN.
    SET ADDRESS OF H TO ADDRESS OF W1.
    SET ADDRESS OF H TO ADDRESS OF W2.
    DISPLAY "OTHER " SEEN.
    STOP RUN.
END PROGRAM S23CADDR.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23CADDS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON LK.
DATA DIVISION.
LINKAGE SECTION.
01 LK PIC X(4).
PROCEDURE DIVISION USING LK.
P1.
    DISPLAY "SUB " LK
    GOBACK.
END PROGRAM S23CADDS.
