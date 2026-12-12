*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: select_when_clause_below_2002
*> rules: [FMT-13.18.51.2]
*> portable: unverified
*> constructs: [select-when-clause-2002]
*>---
*> 13.18.51.2: the SELECT WHEN clause is a COBOL-2002 clause. At COBOL-85 it is refused as a construct of a later edition.
IDENTIFICATION DIVISION.
PROGRAM-ID. SWH85.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "SWH85.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS.
01 F-REC SELECT WHEN OTHER.
    05 F-KEY PIC X(20).
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: select_when_without_code_set_or_format_has_no_effect
*> rules: [GR-13.18.51.4-5, DOC-A.1-173, GR-13.18.51.4-2]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> constructs: [select-when-clause-2002]
*>---
*> 13.18.51.4 GR5: "The implementor shall specify whether a SELECT WHEN clause takes effect for READ statements, for REWRITE statements with the FILE phrase, or for WRITE
*> statements with the FILE phrase, when the associated file-description entry contains neither a CODE-SET clause nor a FORMAT clause." Annex A.1 item 173, docs/conformance/7/
*> DOC-A.1-173.md: in WiseOwl COBOL it takes effect for none. The record tagged Z is selected by no entry and is written and read with status 00, where a
*> file with a CODE-SET or FORMAT clause is I-O status 45 (GR4).
IDENTIFICATION DIVISION.
PROGRAM-ID. SWNO.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "swno.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F RECORD CONTAINS 5 CHARACTERS.
01 F-A SELECT WHEN F-IS-A.
    05 F-KEY PIC X.
        88 F-IS-A VALUE "A".
    05 F-TEXT PIC X(4).
01 F-B SELECT WHEN F-IS-B.
    05 F-B-KEY PIC X.
        88 F-IS-B VALUE "B".
    05 F-B-TEXT PIC X(4).
WORKING-STORAGE SECTION.
01 FS PIC XX.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE "Z" TO F-KEY.
    MOVE "TEXT" TO F-TEXT.
    WRITE F-A.
    DISPLAY "WRITE " FS.
    CLOSE F.
    OPEN INPUT F.
    READ F AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    DISPLAY "READ " FS.
    CLOSE F.
    GOBACK.
END PROGRAM SWNO.
*>--- test
*> id: select_when_sr1_not_level_01
*> rules: [SR-13.18.51.3-1, 2002-SR-13.16.49.2-1]
*> portable: unverified
*> constructs: [select-when-clause-2002]
*>---
*> 13.18.51.3 SR1 (2002 13.16.49.2 SR1): "A SELECT WHEN clause may be specified only at the 01 level of a record description entry". Written at level 05: refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. SSR1.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "SSR1.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS FORMAT CHARACTER DATA.
01 F-REC.
    05 F-KEY PIC X SELECT WHEN OTHER.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: select_when_sr2_all_or_none
*> rules: [SR-13.18.51.3-2, 2002-SR-13.16.49.2-2]
*> portable: unverified
*> constructs: [select-when-clause-2002]
*>---
*> 13.18.51.3 SR2 (2002 13.16.49.2 SR2): "If a SELECT WHEN clause is specified for any record description entry associated with a given file-name, then a
*> SELECT WHEN clause shall be specified for all record description entries associated with that file-name." The second entry has none: refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. SSR2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "SSR2.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS FORMAT CHARACTER DATA.
01 F-A SELECT WHEN F-IS-A.
    05 F-A-KEY PIC X.
        88 F-IS-A VALUE "A".
01 F-B.
    05 F-B-KEY PIC X.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: select_when_sr3_condition_name_once
*> rules: [SR-13.18.51.3-3, 2002-SR-13.16.49.2-3]
*> portable: unverified
*> constructs: [select-when-clause-2002]
*>---
*> 13.18.51.3 SR3 (2002 13.16.49.2 SR3): "A given condition-name-1 shall be specified in the SELECT WHEN clause of only one record description entry associated with a
*> given file-name." F-IS-A is in two: refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. SSR3.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "SSR3.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS FORMAT CHARACTER DATA.
01 F-A SELECT WHEN F-IS-A.
    05 F-A-KEY PIC X.
        88 F-IS-A VALUE "A".
01 F-B SELECT WHEN F-IS-A.
    05 F-B-KEY PIC X.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: select_when_sr4_one_position
*> rules: [SR-13.18.51.3-4, 2002-SR-13.16.49.2-4]
*> portable: unverified
*> constructs: [select-when-clause-2002]
*>---
*> 13.18.51.3 SR4 (2002 13.16.49.2 SR4): "For a given file description entry, all instances of condition-name-1 shall be associated with a conditional variable
*> defined at the same position in the record, with the same usage, and with the same size." F-IS-A is tested of byte 1 and F-IS-B of byte 2: refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. SSR4.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET ISO646 IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "SSR4.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS CODE-SET IS ISO646.
01 F-A SELECT WHEN F-IS-A.
    05 F-A-KEY PIC X.
        88 F-IS-A VALUE "A".
    05 F-A-TEXT PIC X(4).
01 F-B SELECT WHEN F-IS-B.
    05 F-B-FILL PIC X.
    05 F-B-KEY PIC X.
        88 F-IS-B VALUE "B".
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: select_when_sr5_first_elementary_item
*> rules: [SR-13.18.51.3-5, 2002-SR-13.16.49.2-5]
*> portable: unverified
*> constructs: [select-when-clause-2002]
*>---
*> 13.18.51.3 SR5 (2002 13.16.49.2 SR5): "If a FORMAT clause is specified for the file description entry, the conditional variable associated with condition-name-1
*> shall be the first elementary data item in the record description entry." F-IS-A belongs to the second item: refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. SSR5.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "SSR5.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS FORMAT CHARACTER DATA.
01 F-A SELECT WHEN F-IS-A.
    05 F-A-FILL PIC X.
    05 F-A-KEY PIC X.
        88 F-IS-A VALUE "A".
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: select_when_sr6_other_last
*> rules: [SR-13.18.51.3-6, 2002-SR-13.16.49.2-6]
*> portable: unverified
*> constructs: [select-when-clause-2002]
*>---
*> 13.18.51.3 SR6 (2002 13.16.49.2 SR6): "The OTHER phrase may be specified only in the last record description entry associated with a given file." It is in the
*> first of two: refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. SSR6.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "SSR6.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS FORMAT CHARACTER DATA.
01 F-A SELECT WHEN OTHER.
    05 F-A-KEY PIC X.
01 F-B SELECT WHEN F-IS-B.
    05 F-B-KEY PIC X.
        88 F-IS-B VALUE "B".
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
