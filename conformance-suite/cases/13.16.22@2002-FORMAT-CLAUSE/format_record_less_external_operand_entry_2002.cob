*>--- conformance-case
*> id: format_record_less_external_operand_entry_2002
*> rules: [2002-GR-13.16.22.3-2]
*> accept: [2002]
*> constructs: [format-clause-2002]
*> requires: [2002-B.3-6]
*> source-format: free
*> portable: unverified
*>---
*> ISO/IEC 1989:2002 13.16.22.3 GR2 c): "If there are no record description entries associated with the file description entry, the record description entry
*> or data description entry that is selected depends on the input-output operation as follows: 1. If the input-output statement is a READ statement, it is the
*> data description entry of the identifier that is specified in the INTO phrase of that READ statement. 2. If the input-output statement is a WRITE or REWRITE
*> statement and an identifier is specified in the FROM phrase, it is the data description entry of that identifier." GR12: "If the associated file connector
*> is an external file connector, all file description entries in the run unit that are associated with that file connector shall specify the same FORMAT
*> clause". FMRLX1 and FMRLX2 each describe the EXTERNAL file F with that FORMAT clause and no record description entry, so the one file connector is written
*> through the entry of each program's own FROM operand: FMRLX2 writes its group B, then FMRLX1 writes its binary item A after FMRLX2 has run, and FMRLX1
*> reads both back, each through the entry of its own INTO operand (GR11 restores them). Why it can fail: the operand entries of the program that ran last
*> used for another program's statement (A formatted as B, a READ index past that program's list), or a crash.
*> FORMAT BIT DATA: no item is of usage bit, so GR7 transfers each as it is and each value check is exact (the CHARACTER
*> NUMERIC form's bytes are the implementor's).
IDENTIFICATION DIVISION.
PROGRAM-ID. FMRLX1.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMRLX.dat" ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F IS EXTERNAL RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT BIT DATA.
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 A    PIC S9(4) COMP VALUE -1234.
01 A-IN PIC S9(4) COMP VALUE 0.
01 B-IN.
   05 B-TXT PIC X(5).
   05 B-NUM PIC S9(7) PACKED-DECIMAL.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    DISPLAY "OPEN " FS.
    CALL "FMRLX2".
    WRITE FILE F FROM A.
    DISPLAY "WRITE A " FS.
    CLOSE F.
    OPEN INPUT F.
    READ F INTO B-IN.
    DISPLAY "READ B " FS.
    IF B-TXT = "HELLO" AND B-NUM = -77
        DISPLAY "B RESTORED"
    ELSE
        DISPLAY "B WRONG " B-TXT
    END-IF.
    READ F INTO A-IN.
    DISPLAY "READ A " FS.
    IF A-IN = -1234
        DISPLAY "A RESTORED"
    ELSE
        DISPLAY "A WRONG " A-IN
    END-IF.
    CLOSE F.
    STOP RUN.
END PROGRAM FMRLX1.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMRLX2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMRLX.dat" ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS2.
DATA DIVISION.
FILE SECTION.
FD F IS EXTERNAL RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT BIT DATA.
WORKING-STORAGE SECTION.
01 FS2 PIC XX.
01 B.
   05 B-TXT PIC X(5) VALUE "HELLO".
   05 B-NUM PIC S9(7) PACKED-DECIMAL VALUE -77.
PROCEDURE DIVISION.
MAIN2.
    WRITE FILE F FROM B.
    DISPLAY "WRITE B " FS2.
    GOBACK.
END PROGRAM FMRLX2.
