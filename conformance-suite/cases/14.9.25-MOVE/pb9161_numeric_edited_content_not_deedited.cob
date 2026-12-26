*>--- conformance-case
*> id: pb9161_numeric_edited_content_not_deedited
*> rules: [GR-14.6.13.2-4, GR-14.9.25.4-5, 2002-GR-14.5.12.2-2, 2002-GR-14.8.24.3-3, 2014-GR-14.6.12.2-4,
*>    2014-GR-14.9.24.3-5]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> Content no editing can produce sets EC-DATA-INCOMPATIBLE to exist "When a numeric-edited data item is the
*> sending operand of a de-editing MOVE statement" (§2023:14.6.13.2 GR4, §2014:14.6.12.2 GR4,
*> §2002:14.5.12.2 GR2). A MOVE to alphanumeric items, with any number of receivers, and an EVALUATE that
*> compares the characters de-edit nothing. The declarative displays RAISED (kb/Work PB9161).
*>
*> EXPECTED VALUES: ABC in both receivers; the second object, "ABC", is equal; the MOVE to a numeric item,
*> which de-edits, is RAISED. The characters "  7" are what ZZ9 gives for 7, a possible result, so their
*> de-editing MOVE raises nothing: SEVEN, with no second RAISED.
*> "007" has only characters that ZZ9 can give, in an arrangement it never gives: a leading zero is replaced by a
*> space. RAISED again; a compiler that only asks whether the characters are digits and spaces misses it.
>>TURN EC-DATA-INCOMPATIBLE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9161B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TX PIC X(6) VALUE "ABCABC".
01 T REDEFINES TX.
   05 NT PIC ZZ9 OCCURS 2 TIMES.
01 I PIC 9 VALUE 2.
01 A PIC X(3).
01 B PIC X(3).
01 N PIC 9(3).
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
D1.
    DISPLAY "RAISED".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
S SECTION.
M.
    MOVE NT (I) TO A B.
    DISPLAY A.
    DISPLAY B.
    EVALUATE NT (I)
      WHEN "XYZ" DISPLAY "FIRST"
      WHEN "ABC" DISPLAY "SECOND"
      WHEN OTHER DISPLAY "OTHER"
    END-EVALUATE.
    MOVE NT (I) TO N.
    MOVE "  7" TO TX (1:3).
    MOVE NT (1) TO N.
    IF N = 7 DISPLAY "SEVEN" ELSE DISPLAY "NOT SEVEN" END-IF.
    MOVE "007" TO TX (1:3).
    MOVE NT (1) TO N.
    DISPLAY "END".
    STOP RUN.
END PROGRAM PB9161B.
