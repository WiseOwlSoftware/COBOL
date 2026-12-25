*>--- conformance-case
*> id: pb8210_select_when_qualified
*> rules: [FMT-13.18.51.2, 2002-FMT-13.16.49.1, 2014-FMT-13.18.51.1, SR-8.4.2.2.3-1, 2002-SR-8.4.1.1.2-1, 2014-SR-8.4.1.1.2-1,
*>    SR-8.4.2.2.3-4, 2002-SR-8.4.1.1.2-4, 2014-SR-8.4.1.1.2-4,
*>    2002-SR-13.16.49.2-3, 2014-SR-13.18.51.2-3, SR-13.18.51.3-3]
*> accept: {from: 2002}
*> constructs: [format-clause-2002, select-when-clause-2002]
*> requires: [A.3-23, A.4.8]
*> source-format: free
*>---
*> kb/Work PB8210. The operand of the clause is condition-name-1 (§2002:13.16.49.1, §2014:13.18.51.1, §2023:13.18.51.2), and an
*> operand is "User-defined word, including qualification and subscripting if needed" (§2023:5.2.4; §2002:5.1.3 and §2014:5.2.3
*> say "subscription"). §2002:8.4.1.1.2 SR1: "For each nonunique user-defined name that is explicitly referenced, uniqueness shall
*> be established through a sequence of qualifiers that precludes any ambiguity of reference." SR4: "For a condition-name, the
*> hierarchy is that of the associated conditional variable."
*> Both records of the file and an item of working-storage name a level-88 IS-TAG, so each clause qualifies it: by the variable
*> and the record, IN and OF, and by the file. Each record is read back by the entry its clause selects: the first holds a packed
*> number, the second a binary one. §2023:13.18.51.3 SR3: "A given condition-name-1 shall be specified in the SELECT WHEN clause
*> of only one record description entry": the two are different condition-names, though spelled alike. Why it can fail: the qualifier is refused as a word that begins no clause, the name is looked
*> up without its qualifiers, or each clause gets the first IS-TAG declared.
IDENTIFICATION DIVISION.
PROGRAM-ID. P8210Q.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "p8210q.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER NUMERIC DATA.
01 REC-A SELECT WHEN IS-TAG OF F-KEY IN REC-A.
    05 F-KEY  PIC X.
        88 IS-TAG VALUE "A".
    05 A-NUM  PIC S9(5) PACKED-DECIMAL.
01 REC-B SELECT WHEN IS-TAG IN REC-B OF F.
    05 F-KEY  PIC X.
        88 IS-TAG VALUE "B".
    05 B-NUM  PIC S9(4) COMP.
WORKING-STORAGE SECTION.
01 OTHER-ITEM PIC X VALUE "W".
    88 IS-TAG VALUE "W".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F.
    MOVE "B" TO F-KEY OF REC-B.
    MOVE 77 TO B-NUM.
    WRITE REC-B.
    MOVE "A" TO F-KEY OF REC-A.
    MOVE -12345 TO A-NUM.
    WRITE REC-A.
    CLOSE F.
    OPEN INPUT F.
    READ F AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    IF IS-TAG OF REC-B AND B-NUM = 77
        DISPLAY "RECORD B"
    ELSE
        DISPLAY "RECORD B WRONG"
    END-IF.
    READ F AT END DISPLAY "UNEXPECTED END OF FILE" END-READ.
    IF IS-TAG OF REC-A AND A-NUM = -12345
        DISPLAY "RECORD A"
    ELSE
        DISPLAY "RECORD A WRONG"
    END-IF.
    CLOSE F.
    STOP RUN.
