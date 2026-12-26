*>--- conformance-case
*> id: names_qualified_by_a_file_name
*> rules: [FMT-8.4.2.2.2, 2002-FMT-8.4.1.1.1, 2014-FMT-8.4.1.1.1,
*>    SR-8.4.2.2.3-3, 2002-SR-8.4.1.1.2-3, 2014-SR-8.4.1.1.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.4.2.2.2, §2014:8.4.1.1.1, §2002:8.4.1.1.1, formats 1 to 3: a data-name, a condition-name and an index-name with a
*> file-name as the last qualifier, IN or OF, alone or after data qualifiers. The records of F1 and F2 have the same description, so
*> the file-name alone tells the two apart. The records get different values, "ONEYab" and "TWONcd".
*> Y1 and not Y2 is displayed: K is Y in F1 only. The index of the table of F1 is set to 1 and that of F2 to 2: a and d.
*> Fails if a file-name is refused as a qualifier or a reference is resolved to the other file.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24QFN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "s24qfn1.dat".
    SELECT F2 ASSIGN TO "s24qfn2.dat".
DATA DIVISION.
FILE SECTION.
FD F1.
01 R.
    05 G.
        10 A PIC X(3).
        10 K PIC X.
            88 KY VALUE "Y".
    05 T PIC X OCCURS 2 INDEXED BY IX.
FD F2.
01 R.
    05 G.
        10 A PIC X(3).
        10 K PIC X.
            88 KY VALUE "Y".
    05 T PIC X OCCURS 2 INDEXED BY IX.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1 F2
    MOVE "ONEYab" TO R IN F1
    MOVE "TWONcd" TO R OF F2
    DISPLAY A IN F1 " " A OF G OF R OF F2
    IF KY IN F1 DISPLAY "Y1" ELSE DISPLAY "N1" END-IF
    IF KY OF K IN G OF F2 DISPLAY "Y2" ELSE DISPLAY "N2" END-IF
    SET IX OF F1 TO 1
    SET IX IN T IN F2 TO 2
    DISPLAY T OF F1 (IX OF F1) T OF F2 (IX OF F2)
    CLOSE F1 F2
    STOP RUN.
