*>--- conformance-case
*> id: pb9160_evaluate_class_condition_content
*> rules: [SR-14.9.13.3-8, GR-14.9.13.4-3, GR-14.9.13.4-4, GR-14.6.13.2-2,
*>    2002-SR-14.8.12.2-8, 2002-GR-14.8.12.3-3, 2002-GR-14.8.12.3-4, 2002-GR-14.5.12.2-1,
*>    2014-SR-14.9.12.2-8, 2014-GR-14.9.12.3-3, 2014-GR-14.9.12.3-4, 2014-GR-14.6.12.2-2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> A selection object that is a partial expression makes the pair a condition: "The corresponding selection
*> subject is treated as though it were specified by the word TRUE" (§2023:14.9.13.3 SR8, §2014:14.9.12.2 SR8,
*> §2002:14.8.12.2 SR8). So the content of a subject whose every object is a partial expression is referenced when
*> such a condition is evaluated, and not before; a class condition is no reference that raises
*> EC-DATA-INCOMPATIBLE ("a sending item is referenced in a class condition", §2023:14.6.13.2 GR2,
*> §2014:14.6.12.2 GR2, §2002:14.5.12.2 GR1). A subject with an object of another kind "is assigned the value and
*> class of the data item referenced by the identifier" at the beginning of the statement (GR3 a)), a reference
*> like any other. The declarative displays RAISED and resumes after the EVALUATE (kb/Work PB9160).
*>
*> EXPECTED VALUES, from those rules:
*>   1  numeric display "12A", NUMERIC then NOT NUMERIC          -> the second object is true, nothing raised
*>   2  the same subject as the second of two (ALSO)             -> NOT NUMERIC is true, nothing raised
*>   3  a subscripted element                                    -> as 1
*>   4  a class condition joined with a relation of another item -> as 1
*>   5  > 5 after a false NUMERIC: that relation refers to the content    -> RAISED
*>   6  POSITIVE, a sign condition (no class condition)                   -> RAISED
*>   7  relations of the subject that no pair reaches (the first pair of each WHEN is false,
*>      "no more pairs in that WHEN phrase are evaluated", GR4 c))         -> WHEN OTHER, nothing raised
*>   8  a literal object, after a class condition that would be true: GR3 a) assigns the value first -> RAISED
*>   9  a range object likewise                                            -> RAISED
*>   10 content that is numeric: NOT NUMERIC false, > 5 true               -> nothing raised
>>TURN EC-DATA-INCOMPATIBLE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9160A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WX PIC X(3) VALUE "12A".
01 W REDEFINES WX PIC 9(3).
01 GX PIC X(4) VALUE "12ZZ".
01 G REDEFINES GX.
   02 T PIC 99 OCCURS 2 TIMES.
01 I PIC 9 VALUE 2.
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
    EVALUATE W
      WHEN NUMERIC DISPLAY "NUMERIC"
      WHEN NOT NUMERIC DISPLAY "NOT NUMERIC"
    END-EVALUATE.
    DISPLAY "2".
    EVALUATE FL ALSO W
      WHEN 1 ALSO NUMERIC DISPLAY "NUMERIC"
      WHEN 1 ALSO NOT NUMERIC DISPLAY "NOT NUMERIC"
    END-EVALUATE.
    DISPLAY "3".
    EVALUATE T(I)
      WHEN NUMERIC DISPLAY "NUMERIC"
      WHEN NOT NUMERIC DISPLAY "NOT NUMERIC"
    END-EVALUATE.
    DISPLAY "4".
    EVALUATE W
      WHEN NUMERIC AND FL = 1 DISPLAY "NUMERIC"
      WHEN NOT NUMERIC AND FL = 1 DISPLAY "NOT NUMERIC"
    END-EVALUATE.
    DISPLAY "5".
    EVALUATE W
      WHEN NUMERIC DISPLAY "NUMERIC"
      WHEN > 5 DISPLAY "GREATER"
      WHEN NOT NUMERIC DISPLAY "NOT NUMERIC"
    END-EVALUATE.
    DISPLAY "6".
    EVALUATE W
      WHEN NUMERIC DISPLAY "NUMERIC"
      WHEN POSITIVE DISPLAY "POSITIVE"
      WHEN OTHER DISPLAY "OTHER"
    END-EVALUATE.
    DISPLAY "7".
    EVALUATE FL ALSO W
      WHEN 2 ALSO > 5 DISPLAY "GREATER"
      WHEN 3 ALSO POSITIVE DISPLAY "POSITIVE"
      WHEN OTHER DISPLAY "OTHER"
    END-EVALUATE.
    DISPLAY "8".
    EVALUATE W
      WHEN NOT NUMERIC DISPLAY "NOT NUMERIC"
      WHEN 5 DISPLAY "FIVE"
    END-EVALUATE.
    DISPLAY "9".
    EVALUATE W
      WHEN NOT NUMERIC DISPLAY "NOT NUMERIC"
      WHEN 1 THRU 5 DISPLAY "RANGE"
    END-EVALUATE.
    DISPLAY "10".
    MOVE "127" TO WX.
    EVALUATE W
      WHEN NOT NUMERIC DISPLAY "NOT NUMERIC"
      WHEN > 5 DISPLAY "GREATER"
    END-EVALUATE.
    STOP RUN.
END PROGRAM PB9160A.
