*>--- conformance-case
*> id: pb9160_evaluate_not_finite_subject
*> rules: [SR-14.9.13.3-8, GR-14.9.13.4-3, GR-14.6.13.2-3, 2014-SR-14.9.12.2-8, 2014-GR-14.9.12.3-3,
*>    2014-GR-14.6.12.2-3]
*> accept: {from: 2014}
*> source-format: free
*>---
*> A subject of a standard floating-point usage that holds infinity. EC-DATA-NOT-FINITE is set to exist for a
*> reference to it except where "a sending item is referenced in a class condition" or "a sending item is
*> referenced in a sign condition" (§2023:14.6.13.2 GR3, §2014:14.6.12.2 GR3), and a pair whose object is such a
*> partial expression is that condition (§2023:14.9.13.3 SR8, §2014:14.9.12.2 SR8). The declarative displays
*> RAISED and resumes after the EVALUATE (kb/Work PB9160).
*>
*> EXPECTED VALUES: 1 positive infinity is POSITIVE; 2 it is FLOAT-INFINITY; 3 the relations are not reached,
*> OTHER; 4 a relation that is reached, RAISED; 5 a literal object: GR3 a) assigns the value at the beginning,
*> RAISED though no pair reaches it.
>>TURN EC-DATA-NOT-FINITE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9160C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FX PIC X(8).
01 F REDEFINES FX USAGE FLOAT-BINARY-64 HIGH-ORDER-LEFT.
01 FL PIC 9 VALUE 1.
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-NOT-FINITE.
D1.
    DISPLAY "RAISED".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
S SECTION.
M.
    MOVE X"7FF0000000000000" TO FX.
    DISPLAY "1".
    EVALUATE F
      WHEN NEGATIVE DISPLAY "NEGATIVE"
      WHEN POSITIVE DISPLAY "POSITIVE"
    END-EVALUATE.
    DISPLAY "2".
    EVALUATE F
      WHEN FLOAT-NOT-A-NUMBER DISPLAY "NOT A NUMBER"
      WHEN FLOAT-INFINITY DISPLAY "INFINITY"
    END-EVALUATE.
    DISPLAY "3".
    EVALUATE FL ALSO F
      WHEN 2 ALSO > 5 DISPLAY "GREATER"
      WHEN 3 ALSO < 5 DISPLAY "LESS"
      WHEN OTHER DISPLAY "OTHER"
    END-EVALUATE.
    DISPLAY "4".
    EVALUATE F
      WHEN NEGATIVE DISPLAY "NEGATIVE"
      WHEN > 5 DISPLAY "GREATER"
    END-EVALUATE.
    DISPLAY "5".
    EVALUATE FL ALSO F
      WHEN 2 ALSO 5 DISPLAY "FIVE"
      WHEN OTHER DISPLAY "OTHER"
    END-EVALUATE.
    STOP RUN.
END PROGRAM PB9160C.
