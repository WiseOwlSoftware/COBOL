*>--- conformance-case
*> id: pb7744_exact_value_underflow_not_phrase_alone
*> rules: [GR-14.7.5-4, GR-14.7.5-L3.5, 2014-GR-14.7.4-4]
*> accept: {from: 2014}
*> requires: [A.3-14, A.3-17, A.3-22, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7744. The value of FUNCTION ABS over a 54-digit product is an exact value past 38 digits; 1.0E-51 is nearer to zero than a
*> binary32 item holds. NOT ON SIZE ERROR is written alone and EC-SIZE checking is on, so "a SIZE ERROR phrase is not specified".
*> 2023, 14.7.5 case 4: a size error for every resultant, which is unchanged, and the NOT phrase is ignored. No-phrase rule 5 sets
*> EC-SIZE-TRUNCATION only when rounding is PROHIBITED, so none is set here, and it is set by the statements that write PROHIBITED.
*> 2014, 14.7.4 GR4: a size error for the standard floating-point usage FLOAT-BINARY-32, whose no-phrase rule sets EC-SIZE-TRUNCATION
*> whatever the rounding. FLOAT-SHORT is not such a usage and arithmetic is native (GR5), so its item takes zero and NOT runs.
*> 1.0E+51 is farther from zero than either item holds, which is EC-SIZE-TRUNCATION at both editions (2023 rule 4, the control).
>>TURN EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7744.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SMALL-N PIC V9(17) VALUE .00000000000000001.
01 LARGE-N PIC 9(18) VALUE 100000000000000000.
01 FS USAGE FLOAT-SHORT VALUE 7.
01 FB USAGE FLOAT-BINARY-32 VALUE 7.
PROCEDURE DIVISION.
DECLARATIVES.
D-EC SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE.
D-EC-P.
    DISPLAY "  " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-PARA.
    DISPLAY "FLOAT-SHORT"
    COMPUTE FS = FUNCTION ABS (SMALL-N * SMALL-N * SMALL-N)
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-COMPUTE
    IF FS = 7 DISPLAY "  UNCHANGED" END-IF
    IF FS = 0 DISPLAY "  ZERO" END-IF
    MOVE 7 TO FS
    DISPLAY "FLOAT-BINARY-32"
    COMPUTE FB = FUNCTION ABS (SMALL-N * SMALL-N * SMALL-N)
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-COMPUTE
    IF FB = 7 DISPLAY "  UNCHANGED" END-IF
    DISPLAY "PROHIBITED"
    COMPUTE FB ROUNDED MODE IS PROHIBITED = FUNCTION ABS (SMALL-N * SMALL-N * SMALL-N)
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-COMPUTE
    IF FB = 7 DISPLAY "  UNCHANGED" END-IF
    DISPLAY "TOO LARGE"
    COMPUTE FS = FUNCTION ABS (LARGE-N * LARGE-N * LARGE-N)
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-COMPUTE
    IF FS = 7 DISPLAY "  UNCHANGED" END-IF
    COMPUTE FB = FUNCTION ABS (LARGE-N * LARGE-N * LARGE-N)
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-COMPUTE
    IF FB = 7 DISPLAY "  UNCHANGED" END-IF
    DISPLAY "HELD"
    COMPUTE FS = FUNCTION ABS (LARGE-N * LARGE-N * SMALL-N)
        NOT ON SIZE ERROR DISPLAY "  STORED"
    END-COMPUTE
    IF FS > 9.99E+16 AND FS < 1.01E+17 DISPLAY "  1.0E+17" END-IF
    STOP RUN.
