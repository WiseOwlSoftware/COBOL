*>--- conformance-case
*> id: return_into_admitted_receivers
*> rules: [SR-14.9.34.3-2, 2014-SR-14.9.32.2-2, 2002-SR-14.8.32.2-3,
*>    SR-14.9.34.3-3, 2002-SR-14.8.32.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.34.3 SR2: "The INTO phrase may be specified in a RETURN statement: a) If only one record description is subordinate to
*> the sort-merge file description entry, or b) If all record-names associated with file-name-1 and the data item referenced by
*> identifier-1 describe an alphanumeric group item or an elementary item of category alphanumeric or category national."
*> SF has one record, so the receiver may be numeric: 0042 arrives as 42. SN has two national records and a national receiver.
*> Fails if the compiler refuses either statement, or if the receiver has another value.
IDENTIFICATION DIVISION.
PROGRAM-ID. RETINTO23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SF ASSIGN TO "retinto.tmp".
    SELECT SN ASSIGN TO "retinton.tmp".
DATA DIVISION.
FILE SECTION.
SD SF.
01 S-REC PIC X(4).
SD SN.
01 N-REC-1 PIC N(2).
01 N-REC-2 PIC N(2).
WORKING-STORAGE SECTION.
01 W PIC 9(4) VALUE 7.
01 WE PIC ZZZ9.
01 WN PIC N(2).
PROCEDURE DIVISION.
MAIN-P.
    SORT SF ON ASCENDING KEY S-REC INPUT PROCEDURE IS IN-P OUTPUT PROCEDURE IS OUT-P
    SORT SN ON ASCENDING KEY N-REC-1 INPUT PROCEDURE IS IN-N OUTPUT PROCEDURE IS OUT-N
    STOP RUN.
IN-P.
    MOVE "0042" TO S-REC RELEASE S-REC.
OUT-P.
    RETURN SF INTO W AT END DISPLAY "NONE" END-RETURN
    MOVE W TO WE
    DISPLAY "ONE RECORD, NUMERIC" WE.
IN-N.
    MOVE N"ab" TO N-REC-1 RELEASE N-REC-1.
OUT-N.
    RETURN SN INTO WN AT END DISPLAY "NONE" END-RETURN
    IF WN = N"ab" DISPLAY "TWO RECORDS, NATIONAL" ELSE DISPLAY "WRONG" END-IF.
