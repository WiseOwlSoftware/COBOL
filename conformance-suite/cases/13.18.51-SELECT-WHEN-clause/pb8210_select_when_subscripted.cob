*>--- conformance-case
*> id: pb8210_select_when_subscripted
*> rules: [FMT-13.18.51.2, 2002-FMT-13.16.49.1,
*>    2014-FMT-13.18.51.1, SR-8.4.2.3.3-5, 2002-SR-8.4.1.2.2-5,
*>    2014-SR-8.4.1.2.2-5, GR-8.4.2.3.4-2, 2014-GR-8.4.1.2.3-2,
*>    2002-SR-13.16.49.2-5, 2014-SR-13.18.51.2-5,
*>    SR-13.18.51.3-5]
*> accept: {from: 2002}
*> constructs: [select-when-clause-2002]
*> requires: [A.3-27, A.4.8]
*> source-format: free
*>---
*> kb/Work PB8210. The operand of the clause is condition-name-1, a "User-defined word, including qualification and subscripting
*> if needed" (§2023:5.2.4), and "Each table element reference shall be subscripted" (§2002:8.4.1.2.2 SR5, §2014:8.4.1.2.2 SR5,
*> §2023:8.4.2.3.3 SR5). The variable of IS-TWO is the element of a table of two dimensions.
*> File G selects its records by IS-TWO (2 1), the third character of the record, and by IS-B, the third character of the other
*> record. The first record read has the A there and the second the B, so an entry is selected for each and the status is 00.
*> The conditional variable of neither entry is its first elementary item, and G has no FORMAT clause: §2023:13.18.51.3 SR5
*> (§2014:13.18.51.2 SR5, §2002:13.16.49.2 SR5) asks for that only "If a FORMAT clause is specified for the file description entry".
*> Why it can fail: the subscript is refused, or a conditional variable that is not the first item, or the first element of the
*> table is tested, and no entry is selected for the first record ("a record identification failure", §2023:9.1.13.7).
IDENTIFICATION DIVISION.
PROGRAM-ID. P8210S.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8210s.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT G ASSIGN TO "p8210s.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS GS.
DATA DIVISION.
FILE SECTION.
FD F CODE-SET IS AL.
01 F-REC PIC X(6).
FD G CODE-SET IS AL.
01 G-A SELECT WHEN IS-TWO OF G-ELEM OF G-A (2 1).
    05 G-ROW OCCURS 3 TIMES.
        10 G-ELEM PIC X OCCURS 2 TIMES.
            88 IS-TWO VALUE "A".
01 G-B SELECT WHEN IS-B.
    05 FILLER PIC XX.
    05 G-B-KEY PIC X.
        88 IS-B VALUE "B".
    05 FILLER PIC XXX.
WORKING-STORAGE SECTION.
01 GS PIC XX.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE "xxAxxx" TO F-REC.
    WRITE F-REC.
    MOVE "AxBAxx" TO F-REC.
    WRITE F-REC.
    CLOSE F.
    OPEN INPUT G.
    READ G AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    DISPLAY "FIRST " GS " " G-A.
    READ G AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    DISPLAY "SECOND " GS " " G-B.
    CLOSE G.
    STOP RUN.
