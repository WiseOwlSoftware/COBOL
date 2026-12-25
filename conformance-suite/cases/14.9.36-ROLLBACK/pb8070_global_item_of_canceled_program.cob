*>--- conformance-case
*> id: pb8070_global_item_of_canceled_program
*> rules: [GR-14.9.36.4-4, GR-14.9.36.4-3]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*> portable: unverified
*>---

*> §2023:14.9.36.4 GR4: "Those data-items whose containing item has been canceled are not restored". G is described in the containing
*> program, which is not canceled, and the contained program's clause names it; W is the contained program's own. After the CANCEL the
*> ROLLBACK restores G to the start-of-run state 1 (GR3) and leaves W to the CANCEL: the next CALL finds its initial 5. An
*> implementation that drops the canceled program's whole clause displays G 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8070GO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G PIC 9 GLOBAL VALUE 1.
PROCEDURE DIVISION.
    CALL "PB8070GI"
    CANCEL "PB8070GI"
    ROLLBACK
    DISPLAY "G " G
    CALL "PB8070GI"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8070GI.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON G W.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC 9 VALUE 5.
PROCEDURE DIVISION.
    DISPLAY "W " W
    MOVE 2 TO G
    MOVE 6 TO W
    GOBACK.
END PROGRAM PB8070GI.
END PROGRAM PB8070GO.
