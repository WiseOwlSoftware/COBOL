*>--- conformance-case
*> id: pb9163_evaluate_boolean_slice_content
*> rules: [SR-14.9.13.3-8, GR-14.9.13.4-3, GR-14.6.13.2-1, 2002-SR-14.8.12.2-8, 2002-GR-14.8.12.3-3,
*>    2002-GR-14.5.12.2-1, 2014-SR-14.9.12.2-8, 2014-GR-14.9.12.3-3, 2014-GR-14.6.12.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The subject is part of a boolean item whose storage another item writes, so what it holds is WiseOwl COBOL's
*> representation. A pair whose object is a class condition is that class condition ("The corresponding selection
*> subject is treated as though it were specified by the word TRUE", §2023:14.9.13.3 SR8, §2014:14.9.12.2 SR8,
*> §2002:14.8.12.2 SR8), which raises no EC-DATA-INCOMPATIBLE (§2023:14.6.13.2 GR1, §2014:14.6.12.2 GR1,
*> §2002:14.5.12.2 GR1). The declarative displays RAISED and resumes after the EVALUATE (kb/Work PB9163).
*>
*> EXPECTED VALUES, "0A" being no boolean content: 1 and 2 NOT BOOLEAN; 3 the relation that follows a false class
*> condition refers to it, RAISED; 4 no pair reaches the relation, OTHER; 5 a literal object, GR3 a) assigns the
*> value at the beginning, RAISED; 6 the part "10" of the same item is boolean content, TEN.
>>TURN EC-DATA-INCOMPATIBLE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9163A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BX PIC X(4) VALUE "10A1".
01 B REDEFINES BX PIC 1(4) USAGE DISPLAY.
01 P PIC 9 VALUE 2.
01 FL PIC 9 VALUE 1.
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
    DISPLAY "1".
    EVALUATE B(2:2)
      WHEN BOOLEAN DISPLAY "BOOLEAN"
      WHEN NOT BOOLEAN DISPLAY "NOT BOOLEAN"
    END-EVALUATE.
    DISPLAY "2".
    EVALUATE FL ALSO B(P:2)
      WHEN 1 ALSO BOOLEAN DISPLAY "BOOLEAN"
      WHEN 1 ALSO NOT BOOLEAN DISPLAY "NOT BOOLEAN"
    END-EVALUATE.
    DISPLAY "3".
    EVALUATE B(2:2)
      WHEN BOOLEAN DISPLAY "BOOLEAN"
      WHEN = B"01" DISPLAY "EQUAL"
      WHEN OTHER DISPLAY "OTHER"
    END-EVALUATE.
    DISPLAY "4".
    EVALUATE FL ALSO B(2:2)
      WHEN 2 ALSO = B"01" DISPLAY "EQUAL"
      WHEN 1 ALSO BOOLEAN DISPLAY "BOOLEAN"
      WHEN OTHER DISPLAY "OTHER"
    END-EVALUATE.
    DISPLAY "5".
    EVALUATE B(2:2)
      WHEN NOT BOOLEAN DISPLAY "NOT BOOLEAN"
      WHEN B"01" DISPLAY "EQUAL"
    END-EVALUATE.
    DISPLAY "6".
    EVALUATE B(1:2)
      WHEN NOT BOOLEAN DISPLAY "NOT BOOLEAN"
      WHEN B"10" DISPLAY "TEN"
    END-EVALUATE.
    STOP RUN.
END PROGRAM PB9163A.
