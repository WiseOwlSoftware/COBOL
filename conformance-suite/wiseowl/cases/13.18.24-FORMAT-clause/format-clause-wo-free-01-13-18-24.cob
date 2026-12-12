*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: format_clause_below_2002
*> rules: [FMT-13.18.24.2]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> 13.18.24.2: the FORMAT clause is a COBOL-2002 clause (FORMAT is reserved from 2002, 8.9). At COBOL-85 it is refused as a construct of a later edition.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMT85.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMT85.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS FORMAT CHARACTER DATA.
01 F-REC PIC X(20).
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: format_code_set_character_without_image_statuses_91_71
*> rules: [GR-13.18.13.4-6, GR-13.18.24.4-8]
*> accept: [2023]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> 13.18.13.4 GR6 (2002 13.16.13.3 GR6): the alphabet converts the data of a record to its coded character set when it is written. STANDARD-1 is ISO/IEC 646,
*> which has no code for the character E9 hex. A WRITE of a FORMAT CHARACTER record holding it is unsuccessful: status 91 for a record sequential file
*> (9.1.13.11), status 71 for a line sequential one (14.9.51.4 GR23), and the record is not written, so the next WRITE of ABCD answers 00.
*> Why it can fail: the character written as a substitute with status 00, or one status for both organizations.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMW91.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET ISO646 IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMW91.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
    SELECT L ASSIGN TO "FMW71.dat" ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS LS.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER DATA CODE-SET IS ISO646.
01 F-REC.
    05 F-TEXT PIC X(4).
FD L RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER DATA CODE-SET IS ISO646.
01 L-REC.
    05 L-TEXT PIC X(4).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 LS PIC XX.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE X"41E94243" TO F-TEXT.
    WRITE F-REC.
    DISPLAY "WRITE F " FS.
    MOVE "ABCD" TO F-TEXT.
    WRITE F-REC.
    DISPLAY "WRITE F AGAIN " FS.
    CLOSE F.
    OPEN OUTPUT L.
    MOVE X"41E94243" TO L-TEXT.
    WRITE L-REC.
    DISPLAY "WRITE L " LS.
    CLOSE L.
    GOBACK.
END PROGRAM FMW91.
*>--- test
*> id: format_external_file_disagreement
*> rules: [GR-13.18.24.4-12, 2002-GR-13.16.22.3-12]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> 13.18.24.4 GR12 (2002 13.16.22.3 GR12): "If the associated file connector is an external file connector, all file description entries in the run unit that
*> are associated with that file connector shall specify the same FORMAT clause." The two programs of this compilation group describe one external file; one
*> specifies FORMAT CHARACTER and the other none: refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. FEXT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "fext.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F IS EXTERNAL RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS FORMAT CHARACTER DATA.
01 F-REC PIC X(20).
PROCEDURE DIVISION.
MAIN.
    CALL "FEXTINNER".
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. FEXTINNER.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "fext.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F IS EXTERNAL RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS.
01 F-REC PIC X(20).
PROCEDURE DIVISION.
INNER.
    EXIT PROGRAM.
END PROGRAM FEXTINNER.
END PROGRAM FEXT.
*>--- test
*> id: format_file_without_record_description_unsupported
*> rules: [GR-13.18.24.4-2]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> 13.18.24.4 GR2 c): with no record description entry the items to format are those of the READ INTO or WRITE FROM operand. This implementation formats
*> the items of record description entries (docs/conformance/5/A.4.8.md), so the file description entry is refused by name, COBOL7344.
IDENTIFICATION DIVISION.
PROGRAM-ID. FNOR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FNOR.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS FORMAT CHARACTER DATA.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: format_record_with_variable_table_unsupported
*> rules: [GR-13.18.24.4-3]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> 13.18.24.4 GR3: "Elementary data description entries of the selected record description entry are used to determine the data items to be formatted."
*> A dynamic-length item (8.5.1.10, COBOL-2014) is as long as the program last made it, so its image has no fixed place in the record, which this
*> implementation's translation by item needs (docs/conformance/5/A.4.8.md): the record is refused by name, COBOL7344. A table whose size depends on a
*> data item (OCCURS DEPENDING ON) is formatted: format_odo_table_roundtrip_2002.
IDENTIFICATION DIVISION.
PROGRAM-ID. FODO.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FODO.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING FORMAT CHARACTER DATA.
01 F-REC.
    05 F-COUNT PIC 9.
    05 F-ITEM PIC X DYNAMIC LENGTH.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: format_read_external_text_not_a_value_status_30
*> rules: [GR-13.18.24.4-9, GR-9.1.13.6-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> 13.18.24.4 GR9 (2002 13.16.22.3 GR9): on a READ "each selected data item is formatted as necessary to the appropriate internal representation". The
*> external text of a numeric item (a sign and its digits, WiseOwl COBOL's representation under GR10, docs/conformance/7/DOC-A.1-84.md) that holds
*> other characters has no internal representation, and the READ is unsuccessful with a permanent error, status 30 (9.1.13.6 item 1). The file is written
*> without the FORMAT clause as the six characters QQQQQQ and read with FORMAT CHARACTER NUMERIC over a binary item.
*> Why it can fail: a status 00 with a value made of the text, or a crash.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMR30.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMR30.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
    SELECT P ASSIGN TO "FMR30.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER NUMERIC DATA.
01 F-REC.
    05 F-NUM PIC S9(4) COMP.
FD P RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS.
01 P-REC PIC X(6).
WORKING-STORAGE SECTION.
01 FS PIC XX.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT P.
    MOVE "QQQQQQ" TO P-REC.
    WRITE P-REC.
    CLOSE P.
    OPEN INPUT F.
    READ F END-READ.
    DISPLAY "READ " FS.
    CLOSE F.
    GOBACK.
END PROGRAM FMR30.
*>--- test
*> id: format_sr1_records_without_select_when
*> rules: [SR-13.18.24.3-1, 2002-SR-13.16.22.2-1]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> 13.18.24.3 SR1 (2002 13.16.22.2 SR1): "If more than one record description entry is associated with a file description entry in which the FORMAT
*> clause is specified, each of these record description entries shall contain a SELECT WHEN clause." Two entries, neither with one: refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. FSR1.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FSR1.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS FORMAT CHARACTER DATA.
01 F-A.
    05 F-A-KEY PIC X.
01 F-B.
    05 F-B-KEY PIC X.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: format_from_identifier_redefines
*> rules: [SR-13.18.24.3-2, 2002-SR-13.16.22.2-2]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> 13.18.24.3 SR2 (2002 13.16.22.2 SR2): the REDEFINES clause shall not be specified "in the data description entry of the identifier specified in a
*> FROM phrase in a REWRITE or WRITE statement referencing that file description entry". WS-SOURCE holds one: refused at the WRITE.
IDENTIFICATION DIVISION.
PROGRAM-ID. FSR6.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FSR6.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS FORMAT CHARACTER DATA.
01 F-REC PIC X(8).
WORKING-STORAGE SECTION.
01 WS-SOURCE.
    05 WS-NUM PIC 9(8).
    05 WS-TEXT REDEFINES WS-NUM PIC X(8).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    WRITE F-REC FROM WS-SOURCE.
    CLOSE F.
    STOP RUN.
*>--- test
*> id: format_sr2_redefines_in_record
*> rules: [SR-13.18.24.3-2, 2002-SR-13.16.22.2-2, 2002-SR-13.16.42.2-3]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> 13.18.24.3 SR2 (2002 13.16.22.2 SR2): "The REDEFINES clause and the RENAMES clause shall not be specified in a record description entry associated
*> with a file description entry in which a FORMAT clause is specified"; REDEFINES SR3 (2002 13.16.42.2 SR3) says the same of the entries subordinate
*> to such a file description entry. The REDEFINES clause beneath the FORMAT file description entry is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. FSR2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FSR2.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS FORMAT CHARACTER DATA.
01 F-REC.
    05 F-NUM PIC 9(4).
    05 F-TEXT REDEFINES F-NUM PIC X(4).
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: format_sr3_index_item_in_record
*> rules: [SR-13.18.24.3-3, 2002-SR-13.16.22.2-3]
*> portable: unverified
*> constructs: [format-clause-2002]
*>---
*> 13.18.24.3 SR3 (2002 13.16.22.2 SR3): "Data items of class index, message-tag, object, and pointer shall not be specified in a record description
*> entry associated with a file description entry in which a FORMAT clause is specified". A USAGE INDEX item is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. FSR3.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FSR3.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS FORMAT CHARACTER DATA.
01 F-REC.
    05 F-TEXT PIC X(4).
    05 F-INDEX USAGE INDEX.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
