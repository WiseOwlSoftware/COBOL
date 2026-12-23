*>--- conformance-case
*> id: pb8480_national_numeric_sort_key_checked
*> rules: [GR-14.6.13.2-2, GR-14.9.40.4-8, GR-14.9.24.4-3,
*>    2014-GR-14.6.12.2-2, 2014-GR-14.9.36.3-8, 2014-GR-14.9.23.3-3,
*>    2002-GR-14.5.12.2-1, 2002-GR-14.8.36.3-7, 2002-GR-14.8.23.3-3]
*> accept: {from: 2002}
*> requires: [A.4.11, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> A numeric key of USAGE NATIONAL compared by a file SORT and a MERGE with
*> EC-DATA-INCOMPATIBLE checked.
*>
*> The condition is set to exist when a statement references a numeric
*> operand and "the content of that sending operand would evaluate to false
*> in a" numeric class condition (2002 14.5.12.2 GR1, 2014 14.6.12.2 GR2, 2023 14.6.13.2 GR2),
*> and a key is compared by the rules of a relation condition (2002
*> 14.8.36.3 GR7, 2014 14.9.36.3 GR8, 2023 14.9.40.4 GR8). So a key that
*> holds digits and the sign its description calls for sets no condition and
*> every record is returned in order; one that does not is caught.
*>   L1: a leading separate sign, the values 1, 0, -1, -2 in the records
*>       1 to 4: 4 3 2 1.
*>   L2: a trailing separate sign, the same values: 4 3 2 1.
*>   L3: no sign, the values 1 to 4, descending: 4 3 2 1.
*>   L4: a MERGE on the key of L1, the files -2 (4), 0 (2) and -1 (3), 1
*>       (1): 4 3 2 1.
*>   L5: a letter for a digit: CAUGHT.
*>   L6: a digit for the separate sign: CAUGHT.
>>TURN EC-DATA-INCOMPATIBLE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8480B.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S ASSIGN TO "PB8480B.TMP".
    SELECT IN-1 ASSIGN TO "PB8480B1.DAT".
    SELECT IN-2 ASSIGN TO "PB8480B2.DAT".
DATA DIVISION.
FILE SECTION.
SD S.
01 SR.
   05 LS PIC S99 USAGE NATIONAL SIGN IS LEADING SEPARATE.
   05 LX REDEFINES LS PIC N(3).
   05 TS PIC S99 USAGE NATIONAL SIGN IS TRAILING SEPARATE.
   05 KU PIC 99 USAGE NATIONAL.
   05 ID1 PIC 9.
FD IN-1.
01 R1.
   05 K1 PIC S99 USAGE NATIONAL SIGN IS LEADING SEPARATE.
   05 F1 PIC N(5).
   05 ID-1 PIC 9.
FD IN-2.
01 R2.
   05 K2 PIC S99 USAGE NATIONAL SIGN IS LEADING SEPARATE.
   05 F2 PIC N(5).
   05 ID-2 PIC 9.
WORKING-STORAGE SECTION.
01 E PIC X.
01 I PIC 9.
01 BAD PIC N(3) VALUE SPACES.
01 SHOWN PIC X VALUE "Y".
PROCEDURE DIVISION.
DECLARATIVES.
D-INC SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
D-INC-P.
    DISPLAY "  CAUGHT"
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    DISPLAY "L1"
    SORT S ASCENDING KEY LS INPUT PROCEDURE IP OUTPUT PROCEDURE OP
    DISPLAY "L2"
    SORT S ASCENDING KEY TS INPUT PROCEDURE IP OUTPUT PROCEDURE OP
    DISPLAY "L3"
    SORT S DESCENDING KEY KU INPUT PROCEDURE IP OUTPUT PROCEDURE OP
    OPEN OUTPUT IN-1 IN-2
    MOVE SPACES TO F1 F2
    MOVE -2 TO K1 MOVE 4 TO ID-1 WRITE R1
    MOVE SPACES TO F1
    MOVE 0 TO K1 MOVE 2 TO ID-1 WRITE R1
    MOVE -1 TO K2 MOVE 3 TO ID-2 WRITE R2
    MOVE SPACES TO F2
    MOVE 1 TO K2 MOVE 1 TO ID-2 WRITE R2
    CLOSE IN-1 IN-2
    DISPLAY "L4"
    MERGE S ASCENDING KEY LS USING IN-1 IN-2 OUTPUT PROCEDURE OP
    MOVE "N" TO SHOWN
    DISPLAY "L5"
    MOVE N"+0A" TO BAD
    SORT S ASCENDING KEY LS INPUT PROCEDURE IP OUTPUT PROCEDURE OP
    DISPLAY "L6"
    MOVE N"001" TO BAD
    SORT S ASCENDING KEY LS INPUT PROCEDURE IP OUTPUT PROCEDURE OP
    DISPLAY "END"
    STOP RUN.
IP SECTION.
IP-P.
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
       COMPUTE LS = 2 - I
       COMPUTE TS = 2 - I
       MOVE I TO KU ID1
       IF I = 3 AND BAD NOT = SPACES MOVE BAD TO LX END-IF
       RELEASE SR
    END-PERFORM.
OP SECTION.
OP-P.
    MOVE "N" TO E
    PERFORM UNTIL E = "Y"
       RETURN S AT END MOVE "Y" TO E
          NOT AT END
             IF SHOWN = "Y" DISPLAY "  " ID1 END-IF
       END-RETURN
    END-PERFORM.
