*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: select_when_record_name_write_by_edition
*> rules: [GR-13.18.51.4-2, GR-13.18.51.4-4, GR-9.1.13.7-5]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> constructs: [format-clause-2002, select-when-clause-2002]
*>---
*> A WRITE that names record-name-1 (no FILE phrase) of a FORMAT file whose entries carry SELECT WHEN clauses, for a record whose tag no clause selects.
*> 2002 (.2002.out): §2002:13.16.49.3 GR1 (cite.py --check) "Any SELECT WHEN clauses of record description entries specified in the file section are
*> evaluated for READ, REWRITE, and WRITE statements associated with that file when a CODE-SET clause or FORMAT clause is specified", and GR4 "If no record
*> description entry is selected, the input-output operation is unsuccessful and the I-O status is set to a value indicating a record identification
*> failure", which is 45 (§2002:9.1.12.6 GR5): the WRITE of tag Z answers 45 and puts nothing on the medium, so the file holds only the tag B record (WRITE 00),
*> and the READ of it is 00, the next 10.
*> 2014 and 2023 (.out): §2023:13.18.51.4 GR2 (cite.py --check; §2014:13.18.51.3 GR2 prints the same) "SELECT WHEN clauses of record description entries
*> specified in the file section have no effect for statements other than READ statements, REWRITE statements with the FILE phrase, and WRITE statements
*> with the FILE phrase", so WRITE G-A is formatted by the entry it names and is successful (00) whatever the tag holds; it is the READ of that record that
*> evaluates the clauses (GR1) and, none being true, answers 45 (GR4, §2023:9.1.13.7 GR5), as a READ of a record written by any other means would; the next READ is 46
*> (§2023:14.9.30.4 GR21, the previous READ being unsuccessful).
*> Why it can fail: the record-name WRITE evaluating the clauses at 2014 and after (status 45, record dropped), or not evaluating them at 2002.
IDENTIFICATION DIVISION.
PROGRAM-ID. SW4525.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT G ASSIGN TO "SW4525.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS GS.
DATA DIVISION.
FILE SECTION.
FD G RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER DATA.
01 G-A SELECT WHEN G-IS-A.
    05 G-A-KEY PIC X.
        88 G-IS-A VALUE "A".
    05 G-A-TEXT PIC X(4).
01 G-B SELECT WHEN G-IS-B.
    05 G-B-KEY PIC X.
        88 G-IS-B VALUE "B".
    05 G-B-TEXT PIC X(4).
WORKING-STORAGE SECTION.
01 GS PIC XX.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT G.
    MOVE "Z" TO G-A-KEY.
    MOVE "ONE" TO G-A-TEXT.
    WRITE G-A.
    DISPLAY "WRITE Z " GS.
    MOVE "B" TO G-B-KEY.
    MOVE "TWO" TO G-B-TEXT.
    WRITE G-B.
    DISPLAY "WRITE B " GS.
    CLOSE G.
    OPEN INPUT G.
    READ G END-READ.
    DISPLAY "READ 1 " GS " " G-B-KEY.
    READ G END-READ.
    DISPLAY "READ 2 " GS.
    CLOSE G.
    GOBACK.
END PROGRAM SW4525.
*>--- test
*> id: select_when_selects_record
*> rules: [GR-13.18.51.4-3, GR-13.18.51.4-1, SR-13.18.51.3-1, SR-13.18.51.3-2, SR-13.18.51.3-6, FMT-13.18.51.2, GR-13.18.24.4-2, GR-13.18.51.4-2]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> constructs: [format-clause-2002, select-when-clause-2002]
*>---
*> ISO/IEC 1989:2023 13.18.51 (ISO/IEC 1989:2002 13.16.49) SELECT WHEN clause. "The condition-name condition specified in a SELECT WHEN clause is
*> evaluated for each record description entry, in the order the record description entries are written, until the evaluation is true. When the
*> evaluation is true, the associated record description entry is selected for use with the CODE-SET and FORMAT clauses. The evaluation is
*> always true when the OTHER phrase is specified." (GR3; 2002 GR3). Three record description entries share the record area; the first holds a
*> packed number, the second text, the third a binary number, and each is read back by the entry its tag selects. Why it can fail: the wrong
*> entry formats the record (a packed item read as text or the reverse), or OTHER is not the entry the unmatched tag falls to.
IDENTIFICATION DIVISION.
PROGRAM-ID. SWSEL23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "SWSEL23.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER NUMERIC DATA.
01 REC-A SELECT WHEN IS-A.
    05 A-KEY  PIC X.
        88 IS-A VALUE "A".
    05 A-NUM  PIC S9(5) COMP-3.
01 REC-B SELECT WHEN IS-B.
    05 B-KEY  PIC X.
        88 IS-B VALUE "B".
    05 B-TEXT PIC X(6).
01 REC-C SELECT WHEN OTHER.
    05 C-KEY  PIC X.
    05 C-NUM  PIC S9(4) COMP.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE "A" TO A-KEY.
    MOVE -12345 TO A-NUM.
    WRITE REC-A.
    MOVE "B" TO B-KEY.
    MOVE "SECOND" TO B-TEXT.
    WRITE REC-B.
    MOVE "Z" TO C-KEY.
    MOVE 77 TO C-NUM.
    WRITE REC-C.
    CLOSE F.
    OPEN INPUT F.
    READ F AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    IF IS-A AND A-NUM = -12345
        DISPLAY "RECORD A"
    ELSE
        DISPLAY "RECORD A WRONG"
    END-IF.
    READ F AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    IF IS-B AND B-TEXT = "SECOND"
        DISPLAY "RECORD B"
    ELSE
        DISPLAY "RECORD B WRONG"
    END-IF.
    READ F AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    IF NOT IS-A AND NOT IS-B AND C-KEY = "Z" AND C-NUM = 77
        DISPLAY "RECORD OTHER"
    ELSE
        DISPLAY "RECORD OTHER WRONG"
    END-IF.
    CLOSE F.
    GOBACK.
END PROGRAM SWSEL23.
*>--- test
*> id: select_when_no_record_selected_status_45
*> rules: [GR-13.18.51.4-4, GR-9.1.13.7-5, GR-13.18.51.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> constructs: [format-clause-2002, select-when-clause-2002]
*>---
*> ISO/IEC 1989:2023 13.18.51.4 GR4 (ISO/IEC 1989:2002 13.16.49.3 GR4): "If no record description entry is selected, the input-output operation is
*> unsuccessful and the I-O status is set to a value indicating a record identification failure." That value is 45 (9.1.13.7). One physical file is
*> written through a file description entry whose last record description entry is SELECT WHEN OTHER, and read through another whose entries
*> are selected by tags alone: the record tagged Z is selected by no entry, so its READ is unsuccessful with status 45, and the record the
*> tag A selects reads with status 00. Why it can fail: an unmatched record read as the last entry, or status 30 or 04 instead of 45.
IDENTIFICATION DIVISION.
PROGRAM-ID. SW4523.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "SW4523.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT G ASSIGN TO "SW4523.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS GS.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER DATA.
01 F-A SELECT WHEN F-IS-A.
    05 F-A-KEY PIC X.
        88 F-IS-A VALUE "A".
    05 F-A-TEXT PIC X(4).
01 F-ANY SELECT WHEN OTHER.
    05 F-ANY-KEY PIC X.
    05 F-ANY-TEXT PIC X(4).
FD G RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER DATA.
01 G-A SELECT WHEN G-IS-A.
    05 G-A-KEY PIC X.
        88 G-IS-A VALUE "A".
    05 G-A-TEXT PIC X(4).
01 G-B SELECT WHEN G-IS-B.
    05 G-B-KEY PIC X.
        88 G-IS-B VALUE "B".
    05 G-B-TEXT PIC X(4).
WORKING-STORAGE SECTION.
01 GS PIC XX.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE "A" TO F-A-KEY.
    MOVE "ONE" TO F-A-TEXT.
    WRITE F-A.
    MOVE "Z" TO F-ANY-KEY.
    MOVE "TWO" TO F-ANY-TEXT.
    WRITE F-ANY.
    CLOSE F.
    OPEN INPUT G.
    READ G AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    DISPLAY "FIRST " GS.
    READ G AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    DISPLAY "SECOND " GS.
    CLOSE G.
    GOBACK.
END PROGRAM SW4523.
*>--- test
*> id: pb6276-method-select-when-own-condition-name
*> rules: [SR-13.18.51.3-1, GR-13.18.51.4-2]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> constructs: [select-when-clause-2002]
*>---
*> kb/Work PB6276 -- §2023:13.18.51.3 SR1 (cite.py --check) "A SELECT WHEN clause may be specified only at the 01 level of a record
*> description entry in the file, linkage, local-storage, or working-storage section." and §2023:13.18.51.4 GR2 "SELECT WHEN clauses of record
*> description entries specified in the working-storage section, local-storage section, or the linkage section have no effect": the clause of a
*> method's LOCAL-STORAGE record is legal and has no effect, and the condition-name it names is the method's own level-88 K (X = "A", true).
*> The method then tests K and displays METHOD-K; the object declares no K, so the clause names the only level-88 of the spelling there is.
*> Why it can fail: the clause is refused (COBOL7343 "is not the name of a level-88 entry") because the lookup read only the object's
*> condition-name table, which holds no K, and never the method's own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6276M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB6276C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB6276C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB6276C "NEW" RETURNING OBJ
           INVOKE OBJ "SHOW"
           GOBACK.
       END PROGRAM PB6276M.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB6276C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R SELECT WHEN K.
          05 X PIC X VALUE "A".
             88 K VALUE "A".
       PROCEDURE DIVISION.
           IF K
               DISPLAY "METHOD-K"
           ELSE
               DISPLAY "OBJECT-K"
           END-IF.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB6276C.
