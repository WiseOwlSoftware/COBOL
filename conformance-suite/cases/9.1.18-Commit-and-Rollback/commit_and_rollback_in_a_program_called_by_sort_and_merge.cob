*>--- conformance-case
*> id: commit_and_rollback_in_a_program_called_by_sort_and_merge
*> rules: [GR-9.1.18.7-p2, GR-14.9.36.4-2, GR-14.9.7.4-2]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-46, A.4.3, A.4.12]
*> source-format: free
*>---
*> §2023:9.1.18.7: "The exception conditions EC-FLOW-COMMIT and EC-FLOW-ROLLBACK are raised when either of the
*> statements COMMIT or ROLLBACK are attempted to be executed in a procedure or runtime element that is invoked while
*> a merge or a file sort is active."
*> W is under commit and rollback, and "A" is committed. The input procedure of the SORT and the output procedure of
*> the MERGE call CRSUB, which executes a ROLLBACK or a COMMIT. The ROLLBACK raises EC-FLOW-ROLLBACK and restores
*> nothing: W keeps the value set before the statement. The COMMIT raises EC-FLOW-COMMIT and commits nothing: the
*> ROLLBACK after the statement brings "A" back. A compiler that executes the ROLLBACK prints A after the statement,
*> and one that executes the COMMIT prints C or E in place of the A.
*> The USE procedure ends with a RESUME statement, so it does not complete normally (§2023:14.6.13.1.2), and the SORT
*> is terminated (§2023:14.9.40.4 GR17). The program does not use what the SORT would have written.
>>TURN EC-FLOW CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. CRSORT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SF ASSIGN TO "CRSORT.TMP".
    SELECT F1 ASSIGN TO "CRSORT-1.DAT".
    SELECT F2 ASSIGN TO "CRSORT-2.DAT".
    SELECT F3 ASSIGN TO "CRSORT-3.DAT".
I-O-CONTROL.
    APPLY COMMIT ON W.
DATA DIVISION.
FILE SECTION.
SD SF.
01 SR PIC 9(3).
FD F1.
01 R1 PIC 9(3).
FD F2.
01 R2 PIC 9(3).
FD F3.
01 R3 PIC 9(3).
WORKING-STORAGE SECTION.
01 W PIC X VALUE "Z".
01 K PIC X VALUE "R".
01 EOS PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT F1 F2.
    WRITE R1 FROM 10.
    WRITE R2 FROM 20.
    CLOSE F1 F2.
    MOVE "A" TO W.
    COMMIT.
    MOVE "B" TO W.
    MOVE "R" TO K.
    SORT SF ON ASCENDING KEY SR INPUT PROCEDURE IS SORT-IN GIVING F3.
    DISPLAY "AFTER SORT " W.
    MOVE "C" TO W.
    MOVE "C" TO K.
    SORT SF ON ASCENDING KEY SR INPUT PROCEDURE IS SORT-IN GIVING F3.
    DISPLAY "AFTER SORT " W.
    ROLLBACK.
    DISPLAY "ROLLED BACK " W.
    MOVE "D" TO W.
    MOVE "R" TO K.
    MERGE SF ON ASCENDING KEY SR USING F1 F2 OUTPUT PROCEDURE IS MERGE-OUT.
    DISPLAY "AFTER MERGE " W.
    MOVE "E" TO W.
    MOVE "C" TO K.
    MERGE SF ON ASCENDING KEY SR USING F1 F2 OUTPUT PROCEDURE IS MERGE-OUT.
    DISPLAY "AFTER MERGE " W.
    ROLLBACK.
    DISPLAY "ROLLED BACK " W.
    STOP RUN.
SORT-IN SECTION.
SORT-IN-P.
    CALL "CRSUB" USING K.
    MOVE 10 TO SR.
    RELEASE SR.
MERGE-OUT SECTION.
MERGE-OUT-P.
    CALL "CRSUB" USING K.
    MOVE "N" TO EOS.
    PERFORM UNTIL EOS = "Y"
        RETURN SF AT END MOVE "Y" TO EOS END-RETURN
    END-PERFORM.
END PROGRAM CRSORT.
IDENTIFICATION DIVISION.
PROGRAM-ID. CRSUB.
DATA DIVISION.
LINKAGE SECTION.
01 K PIC X.
PROCEDURE DIVISION USING K.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-FLOW.
D1-P.
    EVALUATE FUNCTION EXCEPTION-STATUS
        WHEN "EC-FLOW-COMMIT" DISPLAY "COMMIT REFUSED"
        WHEN "EC-FLOW-ROLLBACK" DISPLAY "ROLLBACK REFUSED"
        WHEN OTHER DISPLAY "OTHER CONDITION"
    END-EVALUATE.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    IF K = "R"
        ROLLBACK
    ELSE
        COMMIT
    END-IF.
    GOBACK.
END PROGRAM CRSUB.
