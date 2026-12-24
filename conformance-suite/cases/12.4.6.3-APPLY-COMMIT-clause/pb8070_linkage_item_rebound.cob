*>--- conformance-case
*> id: pb8070_linkage_item_rebound
*> rules: [GR-12.4.6.3.4-1, GR-14.9.36.4-3, DOC-A.4.3-1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.5]
*> source-format: free
*> portable: unverified
*>---

*> The determination of docs/conformance 5, A.4.3 (e): a linkage item stands for each argument it has been bound to since the last COMMIT
*> or ROLLBACK, and after either statement for the last one alone.
*>   1  the item is bound to A, committed, then bound to B: the ROLLBACK restores A to the COMMIT's "a1" and B to the "b0" it held when
*>      it was first bound.
*>   2  after that ROLLBACK the item stands for B alone: a change of A stays, a change of B is undone.
*>   3  a dynamic-length item takes its argument's length back with its content.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8070LM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC XX VALUE "a0".
01 B PIC XX VALUE "b0".
01 D PIC X DYNAMIC LENGTH VALUE "dyn".
01 E PIC X(5) VALUE "eeeee".
01 N2 PIC XX VALUE "a1".
01 N7 PIC X(7) VALUE "dynamic".
01 N3 PIC XX VALUE "e1".
01 M2 PIC XX VALUE "b1".
01 N1 PIC X(7) VALUE "d".
01 M3 PIC XX VALUE "f1".
PROCEDURE DIVISION.
    CALL "PB8070LS" USING A D E N2 N7 N3
    COMMIT
    MOVE "zz" TO A
    CALL "PB8070LS" USING B D E M2 N1 M3
    ROLLBACK
    DISPLAY A " " B " " D " " E "."
    MOVE "a2" TO A MOVE "b2" TO B
    ROLLBACK
    DISPLAY A " " B
    STOP RUN.
END PROGRAM PB8070LM.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8070LS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON LK LD LE.
DATA DIVISION.
LINKAGE SECTION.
01 LK PIC XX.
01 LD PIC X DYNAMIC LENGTH.
01 LE PIC X(5).
01 NK PIC XX.
01 ND PIC X(7).
01 NE PIC XX.
PROCEDURE DIVISION USING LK LD LE NK ND NE.
    MOVE NK TO LK
    MOVE FUNCTION TRIM(ND) TO LD
    MOVE NE TO LE
    GOBACK.
END PROGRAM PB8070LS.
