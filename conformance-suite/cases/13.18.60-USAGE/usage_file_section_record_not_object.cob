*>--- conformance-case
*> id: usage_file_section_record_not_object
*> rules: [SR-13.18.60.3-15, 2014-SR-13.18.60.2-15,
*>    2002-SR-13.16.58.2-14]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.60.3 SR15: "The USAGE OBJECT REFERENCE clause
*> shall not be specified in the file section."
*> The control of pb183-usage-objref-file-section: the same
*> program with the violation removed (the record of the file is
*> an alphanumeric item).
IDENTIFICATION DIVISION.
PROGRAM-ID. C5C021.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb183g.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 W PIC X.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
