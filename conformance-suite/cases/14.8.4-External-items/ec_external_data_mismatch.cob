*>--- conformance-case
*> id: ec_external_data_mismatch
*> rules: [GR-14.8.4.2-p1, GR-14.8.1-p3, GR-14.6.13.1.6-T13.26]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.11]
*> source-format: free
*>---
*> §2023:14.8.4.2: "For each external file connector, the file status, linage and relative key data items shall be external
*> data items and shall refer to the same corresponding storage in each runtime element."
*> Table 13 of §2023:14.6.13.1.6: EC-EXTERNAL-DATA-MISMATCH is set "because the linage, file status or relative key references
*> are not to the same item in storage for each runtime element".
*> XDMMAIN's entry for XDM-F has LINAGE IS XDM-LN and XDMSUB's has LINAGE IS XDM-LM, two external data items of one
*> description. Checking is enabled in both elements (§2023:14.8.4.1), so the condition is set at the CALL (§2023:14.9.4.4 GR3e),
*> the call is not successful and the ON EXCEPTION phrase runs.
*> XDM-R is a relative file whose RELATIVE KEY is XDR-KN in XDMMAIN and XDR-KM in XDMSUBR, again two external data items of
*> one description, and XDMSUBR differs in nothing else.
*> Fails if XDMSUB or XDMSUBR runs (SUB-RAN, SUBR-RAN), if NOT ON EXCEPTION is taken, or if the condition has another name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XDMMAIN.
       >>TURN EC-EXTERNAL-DATA-MISMATCH CHECKING ON
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XDM-F ASSIGN "xdm-data".
           SELECT XDM-R ASSIGN "xdm-relative"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS XDR-KN.
       DATA DIVISION.
       FILE SECTION.
       FD XDM-F IS EXTERNAL
           LINAGE IS XDM-LN LINES.
       01 XDM-REC PIC X(10).
       FD XDM-R IS EXTERNAL.
       01 XDR-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 XDM-LN IS EXTERNAL PIC 9(2).
       01 XDR-KN IS EXTERNAL PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "XDMSUB"
               ON EXCEPTION
                   DISPLAY "SUB=[" FUNCTION EXCEPTION-STATUS "]"
               NOT ON EXCEPTION
                   DISPLAY "NO-CONDITION"
           END-CALL
           CALL "XDMSUBR"
               ON EXCEPTION
                   DISPLAY "KEY=[" FUNCTION EXCEPTION-STATUS "]"
               NOT ON EXCEPTION
                   DISPLAY "NO-CONDITION"
           END-CALL
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM XDMMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XDMSUB.
       >>TURN EC-EXTERNAL-DATA-MISMATCH CHECKING ON
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XDM-F ASSIGN "xdm-data".
       DATA DIVISION.
       FILE SECTION.
       FD XDM-F IS EXTERNAL
           LINAGE IS XDM-LM LINES.
       01 XDM-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 XDM-LM IS EXTERNAL PIC 9(2).
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB-RAN"
           GOBACK.
       END PROGRAM XDMSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XDMSUBR.
       >>TURN EC-EXTERNAL-DATA-MISMATCH CHECKING ON
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XDM-R ASSIGN "xdm-relative"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS XDR-KM.
       DATA DIVISION.
       FILE SECTION.
       FD XDM-R IS EXTERNAL.
       01 XDR-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 XDR-KM IS EXTERNAL PIC 9(2).
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUBR-RAN"
           GOBACK.
       END PROGRAM XDMSUBR.
