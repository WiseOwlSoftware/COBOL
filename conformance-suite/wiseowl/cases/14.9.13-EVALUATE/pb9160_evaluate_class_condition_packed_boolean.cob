*>--- conformance-case
*> id: pb9160_evaluate_class_condition_packed_boolean
*> rules: [SR-14.9.13.3-8, GR-14.6.13.2-1, GR-14.6.13.2-2, 2002-SR-14.8.12.2-8, 2002-GR-14.5.12.2-1, 2014-SR-14.9.12.2-8,
*>    2014-GR-14.6.12.2-1, 2014-GR-14.6.12.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The case pb9160_evaluate_class_condition_content for a packed-decimal and a boolean subject whose storage another
*> item writes, so what it holds is WiseOwl COBOL's representation. A pair whose object is a class condition is that
*> class condition ("The corresponding selection subject is treated as though it were specified by the word TRUE",
*> §2023:14.9.13.3 SR8, §2014:14.9.12.2 SR8, §2002:14.8.12.2 SR8), which raises no EC-DATA-INCOMPATIBLE
*> (§2023:14.6.13.2 GR1 and GR2, §2014:14.6.12.2 GR1 and GR2, §2002:14.5.12.2 GR1). The bytes "ABC" are no packed
*> digits and sign, and "1X" is no boolean content; a relation refers to it and is RAISED (kb/Work PB9160).
>>TURN EC-DATA-INCOMPATIBLE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9160D.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PX PIC X(3) VALUE "ABC".
01 P REDEFINES PX PIC S9(5) USAGE PACKED-DECIMAL.
01 BX PIC X(2) VALUE "1X".
01 B REDEFINES BX PIC 1(2) USAGE DISPLAY.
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
    EVALUATE P
      WHEN NUMERIC DISPLAY "NUMERIC"
      WHEN NOT NUMERIC DISPLAY "NOT NUMERIC"
    END-EVALUATE.
    DISPLAY "2".
    EVALUATE B
      WHEN BOOLEAN DISPLAY "BOOLEAN"
      WHEN NOT BOOLEAN DISPLAY "NOT BOOLEAN"
    END-EVALUATE.
    DISPLAY "3".
    EVALUATE B
      WHEN BOOLEAN DISPLAY "BOOLEAN"
      WHEN = B"01" DISPLAY "EQUAL"
      WHEN OTHER DISPLAY "OTHER"
    END-EVALUATE.
    STOP RUN.
END PROGRAM PB9160D.
