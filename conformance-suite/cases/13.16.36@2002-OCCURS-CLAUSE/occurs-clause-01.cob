      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-occurs-fmt3-report
      *> rules: [2002-FMT-13.16.36.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> OCCURS format 3 (report-writer), §2002:13.16.36.1:
      *>   OCCURS [integer-1 TO] integer-2 TIMES [DEPENDING ON data-name-1]
      *>   [STEP integer-3], each phrase written at least once.
      *> L1 OCCURS 3 TIMES STEP 4 on an absolute COLUMN 1 (STEP required,
      *>   §2002:13.16.36.2 SR22c): §2002:13.16.36.3 GR12a puts each
      *>   successive occurrence 4 columns right of the preceding one, so
      *>   columns 1, 5, 9; GR11 gives VALUE "AAA" to each repetition:
      *>   [AAA AAA AAA].
      *> L2 OCCURS 3 TIMES with no optional phrase on COLUMN PLUS 2:
      *>   GR10a, each repetition behaves as though it had COLUMN PLUS 2;
      *>   the interval comes from the relative COLUMN (GR12, last
      *>   sentence). Horizontal counter (§2002:13.16.14.3 GR7-GR9):
      *>   0+2=2 (counter 3), 3+2=5 (counter 6), 6+2=8: [ BB BB BB].
      *> L3/L4 OCCURS 2 TIMES on a relative LINE PLUS 1 entry, no STEP:
      *>   GR10c, each repetition behaves as though it had LINE PLUS 1,
      *>   so two consecutive lines [DD] [DD].
      *> L5 OCCURS 1 TO 4 TIMES DEPENDING ON WS-N STEP 4, WS-N = 2: in the
      *>   range 1 to (4 - 1), so GR13 acts as OCCURS 2 TIMES: [CCC CCC].
      *> L6 the same group generated again with WS-N = 0: not in the range
      *>   1 to 3, so GR13 processes it as though TO and DEPENDING were
      *>   absent, integer-2 = 4 occurrences: [CCC CCC CCC CCC].
      *> The DEPENDING entry is the last in its group (SR24).
      *> The report file is read back one character at a time, newline
      *> ending a line, and blank lines are skipped.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCC3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2occ3.txt".
           SELECT CHK ASSIGN TO "g2occ3.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-O3.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-N    PIC 9 VALUE 2.
       01  WS-I    PIC 99 VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-O3 PAGE LIMIT 20 LINES.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) OCCURS 3 TIMES STEP 4
                   VALUE "AAA".
           02  LINE PLUS 1.
               03  COLUMN PLUS 2 PIC X(2) OCCURS 3 TIMES VALUE "BB".
           02  LINE PLUS 1 OCCURS 2 TIMES.
               03  COLUMN 1 PIC X(2) VALUE "DD".
       01  DET-B TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) OCCURS 1 TO 4 TIMES
                   DEPENDING ON WS-N STEP 4 VALUE "CCC".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-O3.
           GENERATE DET-A.
           GENERATE DET-B.
           MOVE 0 TO WS-N.
           GENERATE DET-B.
           TERMINATE R-O3.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM G2OCC3.
      *>--- test
      *> id: g2occ01_cd_record_occurs
      *> rules: [2002-GR-13.16.36.3-1, 2002-GR-13.16.36.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> The OCCURS clause on items of a record description entry that
      *> follows a CD entry (§2002:A.1.1 "The communication description
      *> entry is followed by none, one, or more record description
      *> entries"); the CD facility draws obsolete warning COBOL0903.
      *> §2002:13.16.36.3 GR1 - every clause but OCCURS applies to EACH
      *> occurrence: T1 is PIC X(2) in each occurrence, so "PQR" into
      *> T1(1) and "TUV" into T1(3) truncate on the right and G1 is
      *> PQRSTU; T2 is JUSTIFIED RIGHT in each occurrence, so G2 is
      *> "  A BC"; T3 is PIC 9V9 in each occurrence, so 12.34 aligns to
      *> 2.3 and 5 to 5.0 and G3 is 2350. Fails if any occurrence after
      *> the first loses its PICTURE, JUSTIFIED or scale.
      *> §2002:13.16.36.3 GR4 - integer-2 is the fixed number of
      *> occurrences: LENGTH(G1) = 3 x 2 = 6, LENGTH(G2) = 2 x 3 = 6,
      *> LENGTH(G3) = 2 x 2 = 4; LENGTH(T1(1)) = 2 (one occurrence).
      *> Fails if the table is sized as one occurrence or any other
      *> count.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCC01.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 G1.
              10 T1 PIC X(2) OCCURS 3 TIMES.
           05 G2.
              10 T2 PIC X(3) JUSTIFIED RIGHT OCCURS 2 TIMES.
           05 G3.
              10 T3 PIC 9V9 OCCURS 2 TIMES.
       PROCEDURE DIVISION.
           MOVE "PQR" TO T1(1)
           MOVE "RS"  TO T1(2)
           MOVE "TUV" TO T1(3)
           MOVE "A"   TO T2(1)
           MOVE "BC"  TO T2(2)
           MOVE 12.34 TO T3(1)
           MOVE 5     TO T3(2)
           DISPLAY "G1=[" G1 "] G2=[" G2 "] G3=[" G3 "]"
           DISPLAY "LEN T1 " FUNCTION LENGTH(T1(1))
                   " G1 " FUNCTION LENGTH(G1)
                   " G2 " FUNCTION LENGTH(G2)
                   " G3 " FUNCTION LENGTH(G3)
           GOBACK.
       END PROGRAM G2OCC01.
      *>--- test
      *> id: g2002u-occ-cd-index-range
      *> rules: [2002-GR-13.16.36.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.3 GR2 - the implementor's index range "shall
      *> include at least the value corresponding to the occurrence
      *> number (1 - integer-2) through and including the value
      *> corresponding to the occurrence number (2 * integer-2)"; an index
      *> is modified only by PERFORM VARYING, SEARCH and SET, and a value
      *> one of them creates outside that range sets EC-RANGE-INDEX.
      *> The table is in a record under an OUTPUT CD (§2002:A.1.2.2 SR9),
      *> OCCURS 5, so occurrence numbers -4 through 10 must be legal.
      *> The index moves by PERFORM VARYING only: §2002:14.8.35.3 GR3b
      *> makes a SET UP/DOWN BY outside the table's subscripts a
      *> bound-subscript failure, so SET cannot reach these values.
      *> The implementor range is the signed 64-bit interval
      *> (docs/conformance/7/DOC-A.1-128.md).
      *> EXPECTED, DERIVED FROM THE 2002 TEXT:
      *> LOW  - FROM 5 BY -3 UNTIL IX < -3 visits 5, 2, -1 (3 bodies) and
      *>        stops at -4 = 1 - integer-2: in range, no EC, IX = -4.
      *> HIGH - FROM 1 BY 3 UNTIL IX > 9 visits 1, 4, 7 (3 bodies) and
      *>        stops at 10 = 2 * integer-2: in range, no EC, IX = 10.
      *> OUT  - FROM 1 BY 4611686018427387904 runs the body at 1 and at
      *>        4611686018427387905; the next augment gives 2**63 + 1,
      *>        outside the range: EC-RANGE-INDEX, the declarative runs and
      *>        RESUME AT NEXT STATEMENT (§2002:14.8.31.3 GR2) continues
      *>        after the PERFORM. The index value is then undefined, so it
      *>        is not displayed.
      *> A leg fails if an in-range value raises the EC (a range narrower
      *> than GR2's floor), if IX is not the stopping value, or if the
      *> out-of-range augment raises nothing.
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCIXR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EC-SEEN PIC X VALUE "N".
       01  BODIES  PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  R1.
           05 E PIC 9(2) OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HRANGE SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
       HRANGE-P.
           MOVE "Y" TO EC-SEEN
           DISPLAY "RANGE=" FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 0 TO BODIES
           PERFORM VARYING IX FROM 5 BY -3 UNTIL IX < -3
               ADD 1 TO BODIES
           END-PERFORM
           IF IX = -4
               DISPLAY "LOW BODIES=" BODIES " AT-4 EC=" EC-SEEN
           ELSE
               DISPLAY "LOW BODIES=" BODIES " NOT-4 EC=" EC-SEEN
           END-IF
           MOVE 0 TO BODIES
           PERFORM VARYING IX FROM 1 BY 3 UNTIL IX > 9
               ADD 1 TO BODIES
           END-PERFORM
           IF IX = 10
               DISPLAY "HIGH BODIES=" BODIES " AT10 EC=" EC-SEEN
           ELSE
               DISPLAY "HIGH BODIES=" BODIES " NOT10 EC=" EC-SEEN
           END-IF
           MOVE 0 TO BODIES
           PERFORM VARYING IX FROM 1 BY 4611686018427387904
                   UNTIL IX > 9223372036854775000
               ADD 1 TO BODIES
           END-PERFORM
           DISPLAY "OUT BODIES=" BODIES " EC=" EC-SEEN
           GOBACK.
       END PROGRAM G2OCIXR.
      *>--- test
      *> id: g2002u-occ-cd-odo-group-length
      *> rules: [2002-GR-13.16.36.3-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.3 GR8 - a group with a subordinate variable-table
      *> (format 2) OCCURS is a variable-length data item. a) data-name-1
      *> outside the group: the part of the table used is set by its value
      *> at the start of the operation, and a group with no elementary
      *> item before the table is a zero-length item when that value is
      *> zero; b) data-name-1 inside the group: a sending reference uses
      *> its value, a receiving one the maximum length.
      *> G, G2, GN and BG are records under an OUTPUT CD (§2002:A.1.2.2
      *> SR9); SV is a strongly-typed group in working-storage, since an
      *> item of a STRONG type shall not be implicitly redefined
      *> (§2002:13.16.55.2 SR4), as a CD record is.
      *> FUNCTION LENGTH measures as a sending item (§2002:15.39.3 RV4b),
      *> in alphanumeric, national or boolean positions (RV3, RV2, RV1).
      *> EXPECTED, DERIVED FROM THE 2002 TEXT:
      *> A-RECV  alphanumeric, a): N=5 fills "-----"; N=2 then "ABCDE" is
      *>         received into 2 positions; N=5 shows [AB---].
      *> A-SEND  a): N=2, G sends "AB" to X(8): [AB      ], length 02.
      *> A-ZERO  a): N=0, G is zero-length; a zero-length sender moves as
      *>         SPACE (§2002:14.8.24.3 GR1): [        ], length 00.
      *> B-RECV  b): G2 receives at its maximum length 6, so "3ABCDE"
      *>         sets N2 to 3; DISPLAY sends N2+1 = 4 positions: [3ABC].
      *> B-SEND  b): N2=1, G2 sends 2 positions: [1A      ], length 02.
      *> N-RECV  national group, a): [AB---   ] after the same steps as A.
      *> N-SEND  a): N=3 sends 3 national positions: [AB-     ], length 03.
      *> BIT     bit group, a): N=8 receives B"00000000"; N=3 receives
      *>         B"11111111" into 3 positions; at N=8 BG = B"11100000"
      *>         (EQ); at N=3 its length is 03 boolean positions.
      *> STRONG  strongly-typed group, b): SN=2 gives length 03; SN=4, 05.
      *> Each leg fails if the maximum length is used where the current
      *> one is required or the reverse.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9 VALUE 5.
       01  T   PIC X(8).
       01  TN  PIC N(8).
       01  L   PIC 9(2).
       01  ST TYPEDEF STRONG.
           05 SN PIC 9.
           05 SE PIC X OCCURS 1 TO 5 DEPENDING ON SN.
       01  SV TYPE ST.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK9
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  G.
           05 E PIC X OCCURS 0 TO 5 DEPENDING ON N.
       01  G2.
           05 N2 PIC 9.
           05 E2 PIC X OCCURS 1 TO 5 DEPENDING ON N2.
       01  GN GROUP-USAGE NATIONAL.
           05 EN PIC N OCCURS 1 TO 5 DEPENDING ON N.
       01  BG GROUP-USAGE BIT.
           05 BE PIC 1 OCCURS 0 TO 8 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "-----" TO G
           MOVE 2 TO N
           MOVE "ABCDE" TO G
           MOVE 5 TO N
           DISPLAY "A-RECV [" G "]"
           MOVE 2 TO N
           MOVE G TO T
           MOVE FUNCTION LENGTH(G) TO L
           DISPLAY "A-SEND [" T "] LEN " L
           MOVE 0 TO N
           MOVE "XYZ" TO T
           MOVE G TO T
           MOVE FUNCTION LENGTH(G) TO L
           DISPLAY "A-ZERO [" T "] LEN " L
           MOVE 1 TO N2
           MOVE "3ABCDE" TO G2
           DISPLAY "B-RECV N2=" N2 " [" G2 "]"
           MOVE 1 TO N2
           MOVE G2 TO T
           MOVE FUNCTION LENGTH(G2) TO L
           DISPLAY "B-SEND [" T "] LEN " L
           MOVE 5 TO N
           MOVE N"-----" TO GN
           MOVE 2 TO N
           MOVE N"ABCDE" TO GN
           MOVE 5 TO N
           MOVE GN TO TN
           DISPLAY "N-RECV [" FUNCTION DISPLAY-OF(TN) "]"
           MOVE 3 TO N
           MOVE GN TO TN
           MOVE FUNCTION LENGTH(GN) TO L
           DISPLAY "N-SEND [" FUNCTION DISPLAY-OF(TN) "] LEN " L
           MOVE 8 TO N
           MOVE B"00000000" TO BG
           MOVE 3 TO N
           MOVE B"11111111" TO BG
           MOVE 8 TO N
           IF BG = B"11100000"
               DISPLAY "BIT-RECV EQ"
           ELSE
               DISPLAY "BIT-RECV NE"
           END-IF
           MOVE 3 TO N
           MOVE FUNCTION LENGTH(BG) TO L
           DISPLAY "BIT-SEND LEN " L
           MOVE 2 TO SN OF SV
           MOVE FUNCTION LENGTH(SV) TO L
           DISPLAY "STRONG SN=2 LEN " L
           MOVE 4 TO SN OF SV
           MOVE FUNCTION LENGTH(SV) TO L
           DISPLAY "STRONG SN=4 LEN " L
           GOBACK.
       END PROGRAM G2OCODO.
      *>--- test
      *> id: g2-occurs-cd-level-01
      *> rules: [2002-SR-13.16.36.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR1a - the OCCURS clause shall not be
      *> specified in a data description entry that "Has a level-number
      *> of 01, 66, 77, or 88". R1 is the level-01 record description
      *> entry after an OUTPUT CD and carries OCCURS 3 TIMES, so the
      *> clause is refused. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCN1A.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT.
       01  R1 PIC X(2) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2-occurs-cd-nested-depending
      *> rules: [2002-SR-13.16.36.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR1b - the OCCURS clause shall not be
      *> specified in a data description entry that "Has a
      *> variable-occurrence data item subordinate to it", a
      *> variable-occurrence data item being "A table element that is
      *> repeated a variable number of times" (§2002:4). In a record
      *> after an OUTPUT CD, G has OCCURS 2 TIMES and its subordinate E
      *> has OCCURS 1 TO 3 TIMES DEPENDING ON N, so G's clause is
      *> refused. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCN1B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT.
       01  R1.
           05 G OCCURS 2 TIMES.
              10 E PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2-occurs-report-nested-depending
      *> rules: [2002-SR-13.16.36.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR1b - the OCCURS clause (ALL FORMATS) shall
      *> not be specified in an entry that "Has a variable-occurrence
      *> data item subordinate to it" (§2002:4: "A table element that is
      *> repeated a variable number of times"). In the report group
      *> DET-A, the LINE entry has OCCURS 2 TIMES and its subordinate
      *> COLUMN entry has the format 3 OCCURS 1 TO 4 TIMES DEPENDING ON
      *> WS-N, so the LINE entry's clause is refused. Accepting it fails
      *> the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCN1R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2occn1r.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-RE.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R-RE PAGE LIMIT 20 LINES.
       01  DET-A TYPE DE.
           02  LINE PLUS 1 OCCURS 2 TIMES.
               03  COLUMN 1 PIC X(3) OCCURS 1 TO 4 TIMES
                   DEPENDING ON WS-N STEP 4 VALUE "CCC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2-occurs-ws-nested-depending
      *> rules: [2002-SR-13.16.36.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR1b - the OCCURS clause shall not be
      *> specified in a data description entry that "Has a
      *> variable-occurrence data item subordinate to it" (§2002:4: "A
      *> table element that is repeated a variable number of times").
      *> In working storage, G has OCCURS 2 TIMES and its subordinate E
      *> has OCCURS 1 TO 3 TIMES DEPENDING ON N, so G's clause is
      *> refused. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCN1W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R1.
           05 G OCCURS 2 TIMES.
              10 E PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2-occurs-cd-odo-equal-bounds
      *> rules: [2002-SR-13.16.36.2-15]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR15 - integer-2 shall be greater than
      *> integer-1. OCCURS 3 TO 3 in a record under an OUTPUT CD makes
      *> them equal, so the clause is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCN15.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 REC1.
          05 TB PIC X OCCURS 3 TO 3 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2-occurs-cd-depending-not-integer
      *> rules: [2002-SR-13.16.36.2-16]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR16 - data-name-1 shall describe an integer.
      *> WNF is PIC 9V9, and the table is in a record under an OUTPUT
      *> CD, so the DEPENDING ON phrase is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCN16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WNF PIC 9V9 VALUE 3.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 REC1.
          05 TB PIC X OCCURS 1 TO 3 DEPENDING ON WNF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2-occurs-cd-depending-in-other-record
      *> rules: [2002-SR-13.16.36.2-18]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR18 - data-name-1 shall not occupy a byte
      *> position from the table's first byte to the end of its record.
      *> R1 and R2 both follow one OUTPUT CD, so they implicitly
      *> redefine its record area (§2002:A.1.2.2 SR9): N, byte 1 of R2,
      *> is byte 1 of T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCN18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 R1.
          05 T PIC X OCCURS 1 TO 5 DEPENDING ON N.
       01 R2.
          05 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2-occurs-cd-qualified-names
      *> rules: [2002-SR-13.16.36.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR2 - "Data-name-1 and data-name-2 may be
      *> qualified." In a record after an OUTPUT CD (obsolete warning
      *> COBOL0903), the format 2 table E is written DEPENDING ON M OF
      *> C1 with ASCENDING KEY IS K OF E, and the format 1 table E1 with
      *> DESCENDING KEY IS K OF E1; M and K are each declared more than
      *> once, so only the qualifier picks the item.
      *> LEN: M OF C1 = 3 and M OF C2 = 9. §2002:13.16.36.3 GR7 - M OF
      *> C1 "represents the current number of occurrences", and GR8a
      *> with §2002:15.39.3 RV4b - T, whose data-name-1 is outside it,
      *> uses "only that part of the table area that is specified by
      *> the value" of M OF C1: LENGTH(T) = 3 x 1 = 3. LENGTH(T1) =
      *> 3 x 1 = 3 (format 1, fixed). Fails if M OF C2 is used (9 is
      *> out of the bounds 1 to 4).
      *> E AT / E1 AT: SEARCH ALL uses the KEY phrase (§2002:13.16.36.3
      *> GR3): K OF E holds 1, 2, 3 ascending and the WHEN asks for 2, so
      *> IX is set to occurrence 2; K OF E1 holds 9, 5, 1 descending and
      *> the WHEN asks for 1, so IX1 is set to occurrence 3. Fails if a
      *> KEY phrase is bound to another K.
      *> The lengths are moved to PIC 9 items before DISPLAY so the
      *> implementor-defined DISPLAY form of an integer function
      *> (§2002:14.8.10.3 GR1) does not enter the expectation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCQ2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-P PIC 9.
       01  WS-L1 PIC 9.
       01  WS-L2 PIC 9.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT.
       01  R1.
           05 C1.
              10 M PIC 9.
              10 K PIC 9.
           05 C2.
              10 M PIC 9.
           05 T1.
              10 E1 OCCURS 3 TIMES
                   DESCENDING KEY IS K OF E1 INDEXED BY IX1.
                 15 K PIC 9.
           05 T.
              10 E OCCURS 1 TO 4 TIMES DEPENDING ON M OF C1
                   ASCENDING KEY IS K OF E INDEXED BY IX.
                 15 K PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 3 TO M OF C1
           MOVE 9 TO M OF C2
           MOVE 0 TO K OF C1
           MOVE 1 TO K OF E (1)
           MOVE 2 TO K OF E (2)
           MOVE 3 TO K OF E (3)
           MOVE 9 TO K OF E1 (1)
           MOVE 5 TO K OF E1 (2)
           MOVE 1 TO K OF E1 (3)
           MOVE FUNCTION LENGTH(T) TO WS-L1
           MOVE FUNCTION LENGTH(T1) TO WS-L2
           DISPLAY "LEN T " WS-L1 " T1 " WS-L2
           SEARCH ALL E
              AT END DISPLAY "E NOT FOUND"
              WHEN K OF E (IX) = 2
                 SET WS-P TO IX
                 DISPLAY "E AT " WS-P
           END-SEARCH
           SEARCH ALL E1
              AT END DISPLAY "E1 NOT FOUND"
              WHEN K OF E1 (IX1) = 1
                 SET WS-P TO IX1
                 DISPLAY "E1 AT " WS-P
           END-SEARCH
           GOBACK.
       END PROGRAM G2OCCQ2.
