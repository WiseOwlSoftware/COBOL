*>--- conformance-case
*> id: external-type-record-of-internal-file
*> rules: [SR-13.18.22.3-1, GR-13.18.22.4-3]
*> source-format: free
*> portable: unverified
*>---
*> 13.18.22.4 GR3: records described by an external type "are also external and subject to the same rules"; SR1 admits
*> EXTERNAL in file description entries and in level 1 working-storage entries. F is not external, and 8.6.3 makes the
*> records of a file that is not external internal, so its record is described with no external type.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXTFIL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "extfil.dat".
DATA DIVISION.
FILE SECTION.
FD F.
01 R TYPE T.
WORKING-STORAGE SECTION.
01 T TYPEDEF EXTERNAL.
   05 X PIC X(4).
PROCEDURE DIVISION.
    STOP RUN.
