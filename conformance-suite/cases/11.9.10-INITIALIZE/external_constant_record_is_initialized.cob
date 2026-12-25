*>--- conformance-case
*> id: external_constant_record_is_initialized
*> rules: [GR-11.9.10.4-7, SR-13.16.3-14, SR-13.16.3-13]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:11.9.10.4 GR7: "External items in the Working-storage section are not initialized when runtime elements are put into the
*> initial state, except for those with the CONSTANT RECORD clause." S23EXTS has the OPTIONS paragraph and describes the
*> external record E that S23EXTM set to MAIN before the CALL: E keeps that content. The external constant record CT is
*> initialized, and its item has the initial value of its VALUE clause, not the spaces of the OPTIONS paragraph. P, an
*> ordinary numeric item, is filled with spaces and is not numeric, which shows that the clause is in effect.
*> Fails if E is filled when S23EXTS gets its initial state, or if CT is left without its initial value.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23EXTM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E IS EXTERNAL PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE "MAIN" TO E
    CALL "S23EXTS"
    STOP RUN.
END PROGRAM S23EXTM.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23EXTS.
OPTIONS.
    INITIALIZE ALL TO SPACES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E IS EXTERNAL PIC X(4).
01 P PIC 9(4).
01 CTT TYPEDEF STRONG IS EXTERNAL.
   05 CT-K PIC X(4) VALUE "KEEP".
01 CT IS EXTERNAL CONSTANT RECORD TYPE CTT.
PROCEDURE DIVISION.
SUB-P.
    DISPLAY "E " E
    IF P IS NUMERIC DISPLAY "P IS NUMERIC" ELSE DISPLAY "P IS NOT NUMERIC" END-IF
    DISPLAY "CT " CT-K IN CT
    GOBACK.
END PROGRAM S23EXTS.
