*>--- conformance-case
*> id: 2002-GR-13_16_13_3-2
*> rules: [2002-GR-13.16.13.3-2, 2014-GR-13.18.13.3-2, GR-13.18.13.4-2]
*> accept: {from: 2002}
*> requires: [A.3-27, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.13.3 GR2: "Upon successful processing of an OPEN statement for the file referenced in this file
*> description entry, the coded character set used to represent alphanumeric data on the storage medium is the one
*> referenced by alphabet-name-1; the coded character set used to represent national data on the storage medium is the
*> one referenced by alphabet-name-2." Alphabet A1 is STANDARD-1, so the record is on the medium in the characters of
*> ISO/IEC 646: 48, 69, 20, 31 and 5A in hexadecimal. It is read back through a file description with the clause, which
*> gives the characters again, and through one without it. The OPEN statement of the last one may report the conflict of
*> the file attribute as status 39 (§2002:14.8.26.3 GR8). If it is successful, the record holds the codes of ISO/IEC
*> 646.
*> A compiler that ignores the clause on a machine whose native code is another one displays ANOTHER CODE ON THE MEDIUM.
*> On a machine whose native code contains ISO/IEC 646 no program can show that the clause was ignored.
*> The later texts have the same rule: §2014:13.18.13.3 GR2, §2023:13.18.13.4 GR2.
IDENTIFICATION DIVISION.
PROGRAM-ID. CSRAW.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET A1 IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT OUT-FILE ASSIGN TO "CSRAW.DAT"
        ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT BACK-FILE ASSIGN TO "CSRAW.DAT"
        ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
    SELECT RAW-FILE ASSIGN TO "CSRAW.DAT"
        ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD OUT-FILE CODE-SET IS A1.
01 OUT-REC PIC X(5).
FD BACK-FILE CODE-SET IS A1.
01 BACK-REC PIC X(5).
FD RAW-FILE.
01 RAW-REC PIC X(5).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
RAW-ERR SECTION.
    USE AFTER STANDARD ERROR PROCEDURE ON RAW-FILE.
RAW-P.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT OUT-FILE
    MOVE "Hi 1Z" TO OUT-REC
    WRITE OUT-REC
    CLOSE OUT-FILE
    OPEN INPUT BACK-FILE
    READ BACK-FILE
    DISPLAY "BACK [" BACK-REC "]"
    CLOSE BACK-FILE
    OPEN INPUT RAW-FILE
    IF ST = "39"
        DISPLAY "ISO 646 ON THE MEDIUM"
    ELSE
        READ RAW-FILE
        IF RAW-REC = X"486920315A"
            DISPLAY "ISO 646 ON THE MEDIUM"
        ELSE
            DISPLAY "ANOTHER CODE ON THE MEDIUM"
        END-IF
        CLOSE RAW-FILE
    END-IF
    STOP RUN.
