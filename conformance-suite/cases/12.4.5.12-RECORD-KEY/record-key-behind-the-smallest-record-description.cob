*>--- conformance-case
*> id: record-key-behind-the-smallest-record-description
*> rules: [SR-12.4.5.12.3-4, 2014-SR-12.4.4.11.2-4, 2002-SR-12.3.4.12.2-4]
*> flag: {kind: syntax, at: {from: 2002}, conflict: "the file control
*>    entry names the key, the file description entry has records of varying size, the entry of R1 is the smallest
*>    record, and the entry of K ends behind it"}
*> control: record-key-behind-the-smallest-record-description-control
*> source-format: free
*>---
*> §2023:12.4.5.12.3 SR4: with variable-length records the key "shall be contained within the first n bytes of the record,
*> where n equals the minimum record size specified for the file". The RECORD clause has no FROM phrase, so n is "the least
*> number of bytes described for a record in that file" (§2023:13.18.43.4 GR9): the 10 of R1. K stands at 15 and 16.
*> Fails if the minimum is taken from the FROM phrase alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12KSR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "M12KSR.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS K. *> <<
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE. *> <<
01 R1 PIC X(10). *> <<
01 R2.
    05 H PIC X(14).
    05 K PIC X(2). *> <<
    05 T PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
