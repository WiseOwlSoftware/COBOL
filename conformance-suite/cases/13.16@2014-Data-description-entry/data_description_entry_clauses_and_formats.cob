*>--- conformance-case
*> id: data_description_entry_clauses_and_formats
*> rules: [2014-FMT-13.16.1]
*> accept: [2014]
*> requires: [A.4.5, A.4.14]
*> source-format: free
*>---
*> §2014:13.16.1, the format of a data description entry. This program
*> writes the clauses that the other tests of the row leave out, and each
*> of the formats 2, 3 and 4: ALIGNED, ANY LENGTH, CONSTANT RECORD, DYNAMIC
*> LENGTH with LIMIT, GROUP-USAGE BIT and NATIONAL, SAME AS, GLOBAL, SIGN;
*> the validation clauses CLASS, DEFAULT, DESTINATION, INVALID WHEN,
*> PRESENT WHEN, VARYING and VALIDATE-STATUS; an entry of level 66 with one
*> name, with THROUGH and with THRU; an entry of level 88 with a
*> condition-name, and content validation entries with a condition-name and
*> without one.
*> BITS: 1 and 01. ANY: the subprogram sees the length of the argument.
*> LIMIT: five of six characters fit. 66: A, ABC and BC of ABC. The first
*> VALIDATE: V1 is a space, so its default A goes to its destination; V2 is
*> 9, a value of neither entry of level 88: C, on content. The items of V3
*> go to the elements 1 and 3 of OUT3. The second: V2 is 1, which INVALID
*> WHEN refuses: R, on relation. The third: V2 is 5, allowed by the entry
*> without a condition-name alone: no error. The fourth: V2 is not present,
*> so its 9 is not checked and both status items are initialized
*> (§2014:13.18.62.3 GR7).
IDENTIFICATION DIVISION.
PROGRAM-ID. DDENTRY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  GB GROUP-USAGE IS BIT.
    05  GB1 PIC 1 VALUE B"1".
    05  GB2 PIC 1(2) ALIGNED VALUE B"01".
01  GN GROUP-USAGE NATIONAL.
    05  GN1 PIC N(2) VALUE N"NA".
01  KR CONSTANT RECORD.
    05  KR1 PIC X(3) VALUE "KON".
01  DL PIC X DYNAMIC LENGTH LIMIT IS 5.
01  MODEL GLOBAL.
    05  M1 PIC X(2) VALUE "M1".
01  SM SAME AS MODEL.
01  SG PIC S9(2) SIGN IS TRAILING SEPARATE CHARACTER VALUE -12.
01  SGX PIC -99.
01  R.
    05  R1 PIC X VALUE "A".
    05  R2 PIC X VALUE "B".
    05  R3 PIC X VALUE "C".
        88  R3-IS-C VALUE "C".
66  Q1 RENAMES R1.
66  Q2 RENAMES R1 THROUGH R3.
66  Q3 RENAMES R2 THRU R3.
01  SW PIC X VALUE "Y".
01  V.
    05  V1 PIC X CLASS IS ALPHABETIC DEFAULT IS "A" DESTINATION IS OUT1.
    05  V2 PIC 9 INVALID WHEN V2 = 1 PRESENT WHEN SW = "Y".
        88  V2-OK VALUES 1 THRU 3 ARE VALID.
        88  VALUE 5 IS VALID.
    05  V3 PIC X OCCURS 2 TIMES VARYING I FROM 1 BY 2 DESTINATION OUT3 (I).
01  OUT1 PIC X VALUE "-".
01  OUTS VALUE "----".
    05  OUT3 PIC X OCCURS 4 TIMES.
01  SC PIC X VALIDATE-STATUS IS "C" WHEN ERROR ON CONTENT FOR V2.
01  SR PIC X VALIDATE-STATUS IS "R" WHEN ERROR ON RELATION FOR V2.
PROCEDURE DIVISION.
MAIN-P.
    IF GB1 = B"1" AND GB2 = B"01" DISPLAY "BITS" END-IF
    IF GN = N"NA" DISPLAY "NATIONAL" END-IF
    DISPLAY "CONSTANT " KR1
    MOVE "123456" TO DL
    DISPLAY "LIMIT " DL
    DISPLAY "SAME AS " M1 OF SM
    MOVE SG TO SGX
    DISPLAY "SIGN " SGX
    DISPLAY "66 " Q1 " " Q2 " " Q3
    IF R3-IS-C DISPLAY "88 TRUE" END-IF
    CALL "DDANY" USING R
    MOVE " 9pq" TO V
    PERFORM CHECK-V
    DISPLAY "DESTINATION " OUT1 " " OUTS
    MOVE "Z1pq" TO V
    PERFORM CHECK-V
    MOVE "Z5pq" TO V
    PERFORM CHECK-V
    MOVE "Z9pq" TO V
    MOVE "N" TO SW
    PERFORM CHECK-V
    STOP RUN.
CHECK-V.
    VALIDATE V
    DISPLAY "STATUS [" SC SR "]".
IDENTIFICATION DIVISION.
PROGRAM-ID. DDANY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  N PIC 9.
LINKAGE SECTION.
01  L PIC X ANY LENGTH.
PROCEDURE DIVISION USING L.
MAIN-P.
    MOVE FUNCTION LENGTH (L) TO N
    IF N = 3 DISPLAY "ANY LENGTH " L ELSE DISPLAY "OTHER LENGTH" END-IF
    DISPLAY "GLOBAL " M1 OF MODEL.
END PROGRAM DDANY.
END PROGRAM DDENTRY.
