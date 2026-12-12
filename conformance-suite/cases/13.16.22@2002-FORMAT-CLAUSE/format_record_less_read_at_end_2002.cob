*>--- conformance-case
*> id: format_record_less_read_at_end_2002
*> rules: [2002-GR-13.16.22.3-2]
*> accept: [2002]
*> constructs: [format-clause-2002]
*> source-format: free
*> portable: unverified
*>---
*> The READ of a file with a FORMAT clause and no record description entry formats the record by the data description entry of its INTO operand (ISO/IEC
*> 1989:2002 13.16.22.3 GR2 c1), and its at end and exception paths are those of every READ. 14.8.29.3 GR21: "a) The I-O status value associated with
*> file-name-1 is set to '10' to indicate the at end condition. b) If the AT END phrase is specified in the statement causing the condition, control is
*> transferred to the AT END imperative-statement-1. Any USE AFTER EXCEPTION procedure associated with the file connector referenced by file-name-1 is not
*> executed. ... c) If the AT END phrase is not specified and a USE AFTER EXCEPTION procedure is associated with the file connector ..., that procedure is
*> executed. ... d) If the AT END phrase is not specified and there is no USE AFTER EXCEPTION procedure ..., control is transferred to the end of the READ
*> statement." 9.1.12.6 GR6: "I-O status = 46. A sequential READ statement is attempted referencing a file connector open in the input or I-O mode and no
*> valid next record has been established because: ... b) The preceding READ statement referencing that file connector was unsuccessful." F (with a USE
*> procedure) holds one record: the first READ takes NOT AT END, the second AT END with status 10 and no USE procedure, the third, with no AT END phrase,
*> answers 46 through the USE procedure. G (no USE procedure, empty) answers 10 at the end of the READ. Why it can fail: an operand entry left named after
*> the READ, an at end condition formatted as a record, a crash, or the USE procedure run beside the AT END phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMRLE02.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMRLE02F.dat" ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
    SELECT G ASSIGN TO "FMRLE02G.dat" ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS GS.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER NUMERIC DATA.
FD G RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER NUMERIC DATA.
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 GS PIC XX.
01 A    PIC S9(4) COMP VALUE -1234.
01 A-IN PIC S9(4) COMP VALUE 0.
PROCEDURE DIVISION.
DECLARATIVES.
F-ERR SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
F-ERR-P.
    DISPLAY "USE " FS.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT F.
    WRITE FILE F FROM A.
    CLOSE F.
    OPEN OUTPUT G.
    CLOSE G.
    OPEN INPUT F.
    READ F INTO A-IN
        AT END DISPLAY "AT END " FS
        NOT AT END
            IF A-IN = -1234
                DISPLAY "NOT AT END RESTORED"
            ELSE
                DISPLAY "NOT AT END WRONG " A-IN
            END-IF
    END-READ.
    READ F INTO A-IN
        AT END DISPLAY "AT END " FS
        NOT AT END DISPLAY "NOT AT END " FS
    END-READ.
    READ F INTO A-IN.
    DISPLAY "READ " FS.
    CLOSE F.
    OPEN INPUT G.
    READ G INTO A-IN.
    DISPLAY "READ G " GS.
    CLOSE G.
    STOP RUN.
