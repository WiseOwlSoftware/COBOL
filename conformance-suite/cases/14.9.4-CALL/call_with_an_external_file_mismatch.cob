*>--- conformance-case
*> id: call_with_an_external_file_mismatch
*> rules: [GR-14.9.4.4-3]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:14.9.4.4 GR3 e): "External items are checked to ensure that they comply with the following rules as
*> specified in 14.8.4, External items". When they do not, the condition of the table there is set to exist and
*> the program is not called.
*> §2023:14.8.4.4: for an external file "the rules specified in 12.4.5, File control entry General rule 1 apply",
*> and §2023:12.4.5.3 GR1 a) asks for "The same specification for the OPTIONAL phrase."
*> The first program called describes the file as the calling program does. The second one describes it with
*> OPTIONAL: it does not run, and the condition is EC-EXTERNAL-FILE-MISMATCH. A compiler without the check
*> displays SECOND.
>>TURN EC-EXTERNAL-FILE-MISMATCH CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. CXFM.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT CXFF ASSIGN TO "cxfm.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD CXFF IS EXTERNAL.
01 CXFF-R PIC X(4).
WORKING-STORAGE SECTION.
01 E PIC X(31).
PROCEDURE DIVISION.
M-P.
    CALL "CXFA"
        ON EXCEPTION DISPLAY "FIRST NOT CALLED"
        NOT ON EXCEPTION DISPLAY "FIRST CALLED"
    END-CALL
    CALL "CXFB"
        ON EXCEPTION
            MOVE FUNCTION EXCEPTION-STATUS TO E
            DISPLAY E
        NOT ON EXCEPTION DISPLAY "SECOND CALLED"
    END-CALL
    STOP RUN.
END PROGRAM CXFM.
IDENTIFICATION DIVISION.
PROGRAM-ID. CXFA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT CXFF ASSIGN TO "cxfm.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD CXFF IS EXTERNAL.
01 CXFF-R PIC X(4).
PROCEDURE DIVISION.
M-P.
    DISPLAY "FIRST"
    GOBACK.
END PROGRAM CXFA.
IDENTIFICATION DIVISION.
PROGRAM-ID. CXFB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT OPTIONAL CXFF ASSIGN TO "cxfm.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD CXFF IS EXTERNAL.
01 CXFF-R PIC X(4).
PROCEDURE DIVISION.
M-P.
    DISPLAY "SECOND"
    GOBACK.
END PROGRAM CXFB.
