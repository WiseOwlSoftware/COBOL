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
*> Fails if XDMSUB runs (SUB-RAN), if NOT ON EXCEPTION is taken, or if the condition has another name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XDMMAIN.
       >>TURN EC-EXTERNAL-DATA-MISMATCH CHECKING ON
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XDM-F ASSIGN "xdm-data".
       DATA DIVISION.
       FILE SECTION.
       FD XDM-F IS EXTERNAL
           LINAGE IS XDM-LN LINES.
       01 XDM-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 XDM-LN IS EXTERNAL PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "XDMSUB"
               ON EXCEPTION
                   DISPLAY "SUB=[" FUNCTION EXCEPTION-STATUS "]"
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
