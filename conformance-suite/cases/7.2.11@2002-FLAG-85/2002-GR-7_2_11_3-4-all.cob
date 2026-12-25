*>--- conformance-case
*> id: 2002-GR-7_2_11_3-4-all
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_all_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4 a: "ALL: All of the options apply." The program
*> has a construct of nearly every option after the directive; the
*> marked line holds the one of NUMVAL (GR4 g), which the word ALL alone
*> turns on.
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F854.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET A0 IS NATIVE
>>FLAG-85 ALL
    ALPHABET A0 IS NATIVE
>>FLAG-85 ALL
    ALPHABET A0 IS NATIVE
>>FLAG-85 ALL
    ALPHABET A0 IS NATIVE
>>FLAG-85 ALL
    ALPHABET A1 IS STANDARD-1
    ALPHABET A2 IS STANDARD-2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I PIC 9 VALUE 1.
01 G1.
   05 GE OCCURS 2.
      10 F1 PIC 9 VALUE 3.
01 G2.
   05 F1 PIC 9.
01 ED PIC Z9 VALUE " 7".
01 NUM PIC 99.
01 DA PIC S99 VALUE 7.
01 DB PIC S99 VALUE 2.
01 DQ PIC 99.
01 DR PIC 99.
01 X40 PIC X(40) VALUE "00000000000000000000000000000000000000".
01 N2 PIC 99.
01 R1 PIC 9V9(5).
01 CNT PIC 9 VALUE 3.
01 VG.
   88 VG-OK VALUE "AAA".
   05 TB OCCURS 0 TO 5 DEPENDING ON CNT PIC X.
01 NV PIC 999.
01 NV-E PIC ZZ9.
PROCEDURE DIVISION.
    MOVE CORRESPONDING GE (I) TO G2
    MOVE ED TO NUM
    DIVIDE DA BY DB GIVING DQ REMAINDER DR
    COMPUTE R1 = FUNCTION MAX (FUNCTION RANDOM (3) 2)
    COMPUTE NV = FUNCTION NUMVAL ("12") *> << *> << *> << *> <<
    SET VG-OK TO TRUE
    MOVE VG TO X40
    DISPLAY "[" X40 (1:4) "]"
    DISPLAY "[" X40 (1:4) "]"
    DISPLAY "[" X40 (1:4) "]"
    DISPLAY "[" X40 (1:4) "]"
    MOVE NV TO NV-E
    DISPLAY NV-E
    STOP RUN.
