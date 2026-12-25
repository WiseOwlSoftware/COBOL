*>--- conformance-case
*> id: record-key-in-the-record-of-another-file
*> rules: [SR-12.4.5.12.3-2, 2014-SR-12.4.4.11.2-2, 2002-SR-12.3.4.12.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb699-record-key-outside-record-control
*> source-format: free
*>---
*> §2023:12.4.5.12.3 SR2 (§2014:12.4.4.11.2 SR2 and §2002:12.3.4.12.2 SR2 the same): the key is an item "within a
*> record description entry associated with the file-name specified in this file control entry". O-REC is alphanumeric
*> and is the record of another file, OTHER-F. A compiler that takes any item of the file section accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. RKOTHF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "rkothf.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS O-REC. *> <<
    SELECT OTHER-F ASSIGN TO "rkotho.dat".
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(3).
   05 IX-DATA PIC X(10).
FD OTHER-F.
01 O-REC PIC X(3).
WORKING-STORAGE SECTION.
01 WS-OUTSIDE PIC X(3).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT IXF
    CLOSE IXF
    STOP RUN.
