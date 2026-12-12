      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-value-ws-float-table
      *> rules: [2002-GR-13.16.61.3-1, 2002-SR-13.16.61.2-17]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Working-storage legs of two 2002 rules the 2023 twin reaches
      *> only through
      *> cross-reference rules.
      *> FS FX  §2002:13.16.61.3 GR1 format 1 on FLOAT-SHORT and FLOAT-
      *> EXTENDED: 0.25
      *>     and 125 are exact in radix 2 and 10; COMPUTE ROUNDED into
      *> ZZ9.99 gives
      *>     25.00 (FS*100) and 125.00 (FX) for any approximation
      *> within 0.00005.
      *> FT  GR1 format 2 on a FLOAT-LONG table: 1.5E0 2.5E0 FROM (1)
      *> TO (3) reuses the
      *>     literals (GR12, GR13): 1.5 2.5 1.5, times 10 = 15.00 25.00
      *> 15.00.
      *> FR  GR1 format 3: 88 FR-RANGE VALUE 1.0E0 THRU 2.0E0 on a
      *> FLOAT-LONG item whose
      *>     VALUE is 1.5E0 is true: RANGE.
      *> TE C  §2002:13.16.61.2 SR17 accepted form at 2002 (the 2023
      *> twin's case
      *>     pb505_table_value_geometry does not run at 2002): "P" FROM
      *> (1) TO (2) "Q"
      *>     FROM (3) gives [PPQ]; in two dimensions FROM (1 2) TO (2
      *> 1) is two
      *>     successive elements and FROM (3 1) TO (3 2) two more:
      *> [AABB].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VAL02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FS USAGE FLOAT-SHORT VALUE 2.5E-1.
       01  FX USAGE FLOAT-EXTENDED VALUE 1.25E2.
       01  FT.
           05 FTE USAGE FLOAT-LONG OCCURS 3
              VALUES ARE 1.5E0 2.5E0 FROM (1) TO (3).
       01  FR USAGE FLOAT-LONG VALUE 1.5E0.
           88 FR-RANGE VALUE 1.0E0 THRU 2.0E0.
       01  T.
           05 TE PIC X OCCURS 3 VALUE "P" FROM (1) TO (2) "Q" FROM (3).
       01  T2.
           05 R OCCURS 3.
              10 C PIC X OCCURS 2 VALUE "A" FROM (1 2) TO (2 1)
                 "B" FROM (3 1) TO (3 2).
       01  D PIC ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE D ROUNDED = FS * 100
           DISPLAY "FS=[" D "]"
           COMPUTE D ROUNDED = FX
           DISPLAY "FX=[" D "]"
           COMPUTE D ROUNDED = FTE (1) * 10
           DISPLAY "FT1=[" D "]"
           COMPUTE D ROUNDED = FTE (2) * 10
           DISPLAY "FT2=[" D "]"
           COMPUTE D ROUNDED = FTE (3) * 10
           DISPLAY "FT3=[" D "]"
           IF FR-RANGE
               DISPLAY "FR=RANGE"
           ELSE
               DISPLAY "FR=NOT-RANGE"
           END-IF
           DISPLAY "TE=[" T "]"
           DISPLAY "C=[" C (1 2) C (2 1) C (3 1) C (3 2) "]"
           GOBACK.
       END PROGRAM G2VAL02.
      *>--- test
      *> id: g2-value-cd-record-table
      *> rules: [2002-GR-13.16.61.3-15, 2002-GR-13.16.61.3-1, 2002-SR-13.16.61.2-12, 2002-SR-13.16.61.2-15, 2002-SR-13.16.61.2-16, 2002-SR-13.16.61.2-17]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> VALUE clauses in a record description entry under an output
      *> CD. The record is
      *> the first (only) record of the CD, so it may contain VALUE
      *> clauses
      *> (§2002:A.1.2.2 SR9); communication-section VALUEs take effect
      *> when the program
      *> is placed in its initial state (§2002:13.16.61.3 GR4).
      *> TA  §2002:13.16.61.3 GR15 - "A" "B" FROM (1) TO (4) fills A B
      *> A B (GR12, GR13);
      *>     "C" FROM (2) TO (3) is the later FROM phrase naming
      *> elements 2 and 3, so
      *>     the last specified FROM phrase wins: [ACCB]. Fails if the
      *> first phrase wins
      *>     ([ABAB]) or the second phrase runs past its TO ([ACCC]).
      *> RC  §2002:13.16.61.2 SR15/SR16/SR17 accepted form - one
      *> integer subscript per
      *>     OCCURS level, TO at or after FROM in subscripted-reference
      *> order: (1 2) to
      *>     (2 1) is two successive elements (GR12 odometer), so RC(1
      *> 2) RC(2 1) are A,
      *>     (3 1) to (3 2) are B: [AABB]. Fails if the legal form is
      *> refused or the
      *>     increment is per dimension.
      *> E   §2002:13.16.61.2 SR12 accepted form - a group-level format
      *> 2 VALUE whose
      *>     subordinates are DISPLAY with no JUSTIFIED/SYNCHRONIZED:
      *> [ABAB].
      *> F1 TF FC  §2002:13.16.61.3 GR1 (FORMATS 1, 2, 3, AND 4) - a
      *> float-long item takes
      *>     an approximation of the literal. 1.5, 2.5, 3.5 and 0.5 are
      *> exact in radix
      *>     2 and 10, and COMPUTE ROUNDED of the item times 10 into
      *> ZZ9.99 gives 15.00,
      *>     25.00, 35.00 for any approximation within 0.0005; the
      *> condition-name FC-HALF
      *>     has the characteristics of FC (GR16), so the same literal
      *> makes it true.
      *> COBOL0903 (the communication facility is obsolete) is a
      *> warning, not a refusal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VAL01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC ZZ9.99.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  CREC.
           05 TA PIC X OCCURS 4
              VALUES ARE "A" "B" FROM (1) TO (4) "C" FROM (2) TO (3).
           05 R OCCURS 3.
              10 RC PIC X OCCURS 2 VALUE "A" FROM (1 2) TO (2 1)
                 "B" FROM (3 1) TO (3 2).
           05 E OCCURS 2 VALUE "AB" FROM (1) TO (2).
              10 E1 PIC X.
              10 E2 PIC X.
           05 F1 USAGE FLOAT-LONG VALUE 1.5E0.
           05 TF USAGE FLOAT-LONG OCCURS 2
              VALUES ARE 2.5E0 3.5E0 FROM (1).
           05 FC USAGE FLOAT-LONG VALUE 0.5E0.
              88 FC-HALF VALUE 0.5E0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "TA=[" TA (1) TA (2) TA (3) TA (4) "]"
           DISPLAY "RC=[" RC (1 2) RC (2 1) RC (3 1) RC (3 2) "]"
           DISPLAY "E=[" E (1) E (2) "]"
           COMPUTE D ROUNDED = F1 * 10
           DISPLAY "F1=[" D "]"
           COMPUTE D ROUNDED = TF (1) * 10
           DISPLAY "TF1=[" D "]"
           COMPUTE D ROUNDED = TF (2) * 10
           DISPLAY "TF2=[" D "]"
           IF FC-HALF
               DISPLAY "FC=HALF"
           ELSE
               DISPLAY "FC=NOT-HALF"
           END-IF
           GOBACK.
       END PROGRAM G2VAL01.
      *>--- test
      *> id: g2-value-cd-condition-name
      *> rules: [2002-GR-13.16.61.3-16]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR16 - "The characteristics of a
      *> condition-name are implicitly those of its conditional
      *> variable."  The conditional variables are items of a record
      *> description entry following a CD entry (§2002:A.1.1.2).
      *> S2 is signed numeric (stored "012-" with its group's
      *> SIGN TRAILING SEPARATE): S2-NEG (-999 THRU -1) is a numeric
      *> test, true for -12 and false for +12, and SET S2-NEG TO TRUE
      *> stores -999 as a signed numeric value, "999-".  An alphanumeric
      *> reading of "012-" would not fall in the range.
      *> B1 is numeric-edited (PIC 999 BLANK WHEN ZERO,
      *> §2002:13.16.8.3 GR2), class alphanumeric: B1-ZERO ("   ") is
      *> true after MOVE 0 (the item holds spaces, §2002:13.16.8.3 GR1)
      *> and B1-SEVEN ("007") after MOVE 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VAL06.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC SIGN IS TRAILING SEPARATE.
           05 S2 PIC S9(3).
              88 S2-NEG VALUES -999 THRU -1.
           05 B1 PIC 9(3) BLANK WHEN ZERO.
              88 B1-ZERO VALUE "   ".
              88 B1-SEVEN VALUE "007".
       PROCEDURE DIVISION.
       P-PARA.
           MOVE -12 TO S2
           IF S2-NEG DISPLAY "S2-NEG TRUE" ELSE DISPLAY "S2-NEG FALSE"
           END-IF
           MOVE 12 TO S2
           IF S2-NEG DISPLAY "S2-NEG TRUE" ELSE DISPLAY "S2-NEG FALSE"
           END-IF
           SET S2-NEG TO TRUE
           DISPLAY "S2=[" CDREC(1:4) "]"
           MOVE 0 TO B1
           IF B1-ZERO DISPLAY "B1-ZERO TRUE" ELSE
               DISPLAY "B1-ZERO FALSE" END-IF
           IF B1-SEVEN DISPLAY "B1-SEVEN TRUE" ELSE
               DISPLAY "B1-SEVEN FALSE" END-IF
           MOVE 7 TO B1
           IF B1-ZERO DISPLAY "B1-ZERO TRUE" ELSE
               DISPLAY "B1-ZERO FALSE" END-IF
           IF B1-SEVEN DISPLAY "B1-SEVEN TRUE" ELSE
               DISPLAY "B1-SEVEN FALSE" END-IF
           GOBACK.
       END PROGRAM G2VAL06.
      *>--- test
      *> id: g2-value-report-suppress
      *> rules: [2002-GR-13.16.61.3-18]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR18 - a format 4 VALUE is the content of the
      *> printable item
      *> whenever it is printed, except that GROUP INDICATE or PRESENT
      *> WHEN may suppress
      *> it. Three GENERATEs of one detail group on one page with WS-K
      *> = 1, 2, 1:
      *> GGG has GROUP INDICATE, printed only on the first GENERATE
      *> after INITIATE
      *> (§2002:13.16.26.3 GR1); PPP has PRESENT WHEN WS-K = 1, absent
      *> when false
      *> (§2002:13.16.39.3 GR2). The report file is read back and each
      *> line shown
      *> between brackets: [GGG PPP 1], [        2], [    PPP 1]. Fails
      *> if a
      *> suppressed VALUE prints, or a VALUE that should print does
      *> not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VAL04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2val04.txt".
           SELECT CHK ASSIGN TO "g2val04.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-V.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-K   PIC 9 VALUE 0.
       01  WS-I   PIC 99 VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-V PAGE LIMIT 20 LINES.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) VALUE "GGG" GROUP INDICATE.
               03  COLUMN 5 PIC X(3) VALUE "PPP" PRESENT WHEN WS-K = 1.
               03  COLUMN 9 PIC 9 SOURCE WS-K.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-V.
           MOVE 1 TO WS-K GENERATE DET-A.
           MOVE 2 TO WS-K GENERATE DET-A.
           MOVE 1 TO WS-K GENERATE DET-A.
           TERMINATE R-V.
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
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE (1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM G2VAL04.
      *>--- test
      *> id: g2-value-file-table-initialize
      *> rules: [2002-GR-13.16.61.3-2, 2002-GR-13.16.61.3-15]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR2 (banded FORMATS 1 AND 2) - "In the file
      *> section, VALUE
      *> clauses take effect only during the execution of an INITIALIZE
      *> statement. The
      *> initial value of the data items in the file section is
      *> undefined." The record
      *> is given known content first (MOVE "zzzzz") because its
      *> initial value is
      *> undefined and may not be asserted. INITIALIZE FREC ALL TO
      *> VALUE
      *> (§2002:14.8.19.3 GR5c.1 b., GR6 a) 3.) applies the format 2
      *> VALUE of T1 and
      *> the format 1 VALUE of E1. T1: "A" "B" FROM (1) with no TO runs
      *> to the
      *> maximum (GR14) giving A B A B; "C" FROM (2) runs 2..4 and, as
      *> the last
      *> FROM phrase (GR15), wins there: A C C C. E1 is E. Expected
      *> [ACCCE]; every
      *> occurrence is keyed. Fails if the file-section VALUE is
      *> ignored by INITIALIZE
      *> ([zzzzz]) or the first FROM phrase wins.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VAL05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2val05.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FREC.
           05 T1 PIC X OCCURS 4
              VALUES ARE "A" "B" FROM (1) "C" FROM (2).
           05 E1 PIC X VALUE "E".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "zzzzz" TO FREC
           DISPLAY "BEFORE=[" FREC "]"
           INITIALIZE FREC ALL TO VALUE
           DISPLAY "AFTER=[" FREC "]"
           CLOSE F
           GOBACK.
       END PROGRAM G2VAL05.
      *>--- test
      *> id: g2-value-linkage-initialize
      *> rules: [2002-GR-13.16.61.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR3 - "In the linkage section, VALUE clauses
      *> take effect only
      *> during the execution of an explicit or implicit INITIALIZE
      *> statement." Format 1
      *> (data-item) VALUEs L-A, L-B and a format 2 (table) VALUE L-T
      *> (the rule is
      *> banded FORMATS 1 AND 2) on a linkage record. ON ENTRY shows
      *> the caller's
      *> argument [...999...], not the VALUEs (the "only" half);
      *> INITIALIZE ... ALL
      *> TO VALUE (§2002:14.8.19.3 GR5c.1.b and GR6 a) 3.) gives
      *> ABC, 123 and the
      *> table X Y X ("X" "Y" reused to TO (3), §2002:13.16.61.3 GR12,
      *> GR13):
      *> [ABC123XYX] (the operative half); the caller sees [ABC123XYX]
      *> because the
      *> argument is passed by reference. Every occurrence is keyed, so
      *> no
      *> unspecified occurrence is asserted.
      *> Fails if the VALUEs are applied on entry or not applied by the
      *> INITIALIZE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VAL03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-REC.
           05 W-A PIC X(3) VALUE "...".
           05 W-B PIC 9(3) VALUE 999.
           05 W-T PIC X(3) VALUE "...".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "G2VAL03S" USING W-REC
           DISPLAY "CALLER AFTER=[" W-REC "]"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VAL03S.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-REC.
           05 L-A PIC X(3) VALUE "ABC".
           05 L-B PIC 9(3) VALUE 123.
           05 L-T PIC X OCCURS 3
              VALUES ARE "X" "Y" FROM (1) TO (3).
       PROCEDURE DIVISION USING L-REC.
       MAIN-S.
           DISPLAY "ON ENTRY=[" L-REC "]"
           INITIALIZE L-REC ALL TO VALUE
           DISPLAY "AFTER INITIALIZE=[" L-REC "]"
           GOBACK.
       END PROGRAM G2VAL03S.
       END PROGRAM G2VAL03.
      *>--- test
      *> id: g2-value-ext-based-initialize
      *> rules: [2002-GR-13.16.61.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR4 legs a) and b), showing ONLY content the
      *> 2002 text defines. GR4 closes: "the values of other data items
      *> and indexes are undefined", so nothing is displayed before a
      *> VALUE clause takes effect, and an occurrence the format 2
      *> clause gives no literal (XE(3), BE(3)) is not displayed after
      *> an INITIALIZE ... ALL TO VALUE.
      *> X  GR4 a) - an external item takes its VALUE "during the
      *>    execution of an INITIALIZE statement": after INITIALIZE X
      *>    ALL TO VALUE, X(1:4) is [AABB] (FROM (1) TO (2), GR13).
      *> B  GR4 b) - a based item takes its VALUE "during the execution
      *>    of an ALLOCATE or an explicit or implicit INITIALIZE".
      *>    ALLOCATE B INITIALIZED acts as INITIALIZE B WITH FILLER ALL
      *>    TO VALUE THEN TO DEFAULT (§2002:14.8.3.3 GR7), so all of B
      *>    is defined: BE(3) takes the alphanumeric default, spaces,
      *>    and B is [AABB  ]. Then MOVE ALL "." and an explicit
      *>    INITIALIZE B ALL TO VALUE restore B(1:4) to [AABB].
      *> Fails if a VALUE does not take effect on either occasion.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VQ03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X EXTERNAL.
          05 XE PIC X(2) OCCURS 3 VALUES ARE "AA" "BB" FROM (1) TO (2).
       01 PTR USAGE POINTER.
       LINKAGE SECTION.
       01 B BASED.
          05 BE PIC X(2) OCCURS 3 VALUES ARE "AA" "BB" FROM (1) TO (2).
       PROCEDURE DIVISION.
           INITIALIZE X ALL TO VALUE
           DISPLAY "X-INIT=[" X(1:4) "]"
           ALLOCATE B INITIALIZED RETURNING PTR
           DISPLAY "B-ALLOC=[" B "]"
           MOVE ALL "." TO B
           INITIALIZE B ALL TO VALUE
           DISPLAY "B-INIT=[" B(1:4) "]"
           FREE PTR
           GOBACK.
       END PROGRAM G2VQ03.
      *>--- test
      *> id: g2-value-cd-initial-image
      *> rules: [2002-GR-13.16.61.3-4, 2002-GR-13.16.61.3-6, 2002-GR-13.16.61.3-7, 2002-GR-13.16.61.3-8, 2002-GR-13.16.61.3-12, 2002-GR-13.16.61.3-13, 2002-GR-13.16.61.3-14, 2002-GR-13.16.61.3-17, 2002-SR-13.16.61.2-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Format 1, 2 and 3 VALUE clauses in the record description
      *> entry under an output CD. The 2002 VALUE clause governs
      *> communication section items (§2002:13.16.61 opening
      *> paragraph); the record is the CD's only record, so it may
      *> carry VALUE clauses. COBOL0903 (the communication facility
      *> is obsolete) is a warning, not a refusal.
      *> INIT  §2002:13.16.61.3 GR4 - communication-section VALUEs
      *>       take effect when the program is placed in initial state
      *>       (every line before AFTER-INIT) and during INITIALIZE
      *>       ... ALL TO VALUE (AFTER-INIT restores A1, E3, J1, B2 and
      *>       N2 after they were overwritten). Fails if a CD record is
      *>       not seeded, or INITIALIZE does not re-apply the VALUE.
      *> N1 N3 §2002:13.16.61.2 SR2 accepted legs - 1200 for 99PP and
      *>       .0012 for VPP99 have zero in every P position and need no
      *>       truncation: N1 moved to 9(4) is 1200, N3 * 10000 is 0012.
      *> N2    §2002:13.16.61.3 GR7 with §2002:14.5.8 rule 1a - 1.5 in
      *>       9(3)V99 aligns by decimal point with zero fill, so N2 * 100
      *>       is 150 (shown through 9(4): 0150; DISPLAY of N2 itself is an
      *>       implementor conversion, §2002:14.8.10.3 GR1, so not shown).
      *> E1 E3 E4  §2002:13.16.61.2 SR8 / GR7 - editing characters count
      *>       in the size but no editing happens: XX/XX holds "ABCD "
      *>       (5 positions, '/' not inserted), ZZ9 holds "007" (no zero
      *>       suppression), ZZ9.99 holds "001.50" (SR4: numeric-edited
      *>       of usage display is class alphanumeric, alphanumeric
      *>       literal). Fails if the literal is edited on initialization.
      *> E2    §2002:13.16.61.2 SR5 accepted leg - numeric-edited of usage
      *>       national is class national and takes N"1.00".
      *> BL    §2002:13.16.61.2 SR6 accepted leg - B"10" in PIC 1(2).
      *> B1 B2 §2002:13.16.61.3 GR8 - BLANK WHEN ZERO does not blank the
      *>       initial value: ZERO fills ZZ9.99 with six zeros
      *>       (§2002:8.3.1.2.5.3 GR2b), "000.00" stays "000.00".
      *> J1    §2002:13.16.61.3 GR7 - JUSTIFIED RIGHT is ignored: "AB   ".
      *> T1 T5 T4 T6  §2002:13.16.61.3 GR12/GR13/GR14 - T1 "P" FROM (1)
      *>       TO (2) "Q" FROM (3) is PPQ; T4 "A" "B" FROM (1) TO (3)
      *>       reuses the literals: ABA; T5 "M" "N" FROM (2) with no TO
      *>       runs to the maximum (GR14): MNM in T5(2..4); T6C "A" "B"
      *>       "C" FROM (1 2) TO (2 2) carries the least inclusive
      *>       subscript into the next dimension (GR12): (1 2)=A (2 1)=B
      *>       (2 2)=C. T4(4) and T5(1) are not shown: no literal is
      *>       given for them, so their values are undefined (GR4).
      *> OD IX §2002:13.16.61.3 GR6 - OD is initialized as if IX held 5,
      *>       then IX's own VALUE 3 is placed: IX=3, and after MOVE 5
      *>       TO IX all five OD occurrences are Z. Fails if only three
      *>       occurrences are seeded.
      *> C1    §2002:13.16.61.3 GR10 and SR24 via §2002:14.6.7 GR1 -
      *>       1 THRU 3 includes both ends: 1 and 3 true, 4 false;
      *>       §2002:13.16.61.3 GR17 - SET C1-LOW TO FALSE places 50; the
      *>       initial 5 is also a false value (GR17 NOTE).
      *> A1    §2002:13.16.61.3 GR10 and SR24 via §2002:14.6.7 GR2 -
      *>       "AA" THRU "AZ" IN STANDARD-1 (ASCII order): AA, AB, AZ in
      *>       range, BA not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VQ01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPH IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W4 PIC 9(4).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  CR.
           05 N1 PIC 99PP VALUE 1200.
           05 N2 PIC 9(3)V99 VALUE 1.5.
           05 N3 PIC VPP99 VALUE .0012.
           05 E1 PIC ZZ9.99 VALUE "001.50".
           05 E2 PIC 9.99 USAGE NATIONAL VALUE N"1.00".
           05 E3 PIC XX/XX VALUE "ABCD".
           05 E4 PIC ZZ9 VALUE "007".
           05 B1 PIC ZZ9.99 BLANK WHEN ZERO VALUE ZERO.
           05 B2 PIC ZZ9.99 BLANK WHEN ZERO VALUE "000.00".
           05 J1 PIC X(5) JUSTIFIED RIGHT VALUE "AB".
           05 BL PIC 1(2) VALUE B"10".
           05 T1 PIC X OCCURS 3 VALUE "P" FROM (1) TO (2) "Q" FROM (3).
           05 T4 PIC X OCCURS 4 VALUE "A" "B" FROM (1) TO (3).
           05 T5 PIC X OCCURS 4 VALUE "M" "N" FROM (2).
           05 T6 OCCURS 2.
              10 T6C PIC X OCCURS 2 VALUE "A" "B" "C" FROM (1 2)
                 TO (2 2).
           05 C1 PIC 99 VALUE 5.
              88 C1-LOW VALUE 1 THRU 3 WHEN SET TO FALSE IS 50.
           05 A1 PIC X(2) VALUE "AB".
              88 A1-R VALUE "AA" THRU "AZ" IN ALPH.
           05 IX PIC 9 VALUE 3.
           05 OD PIC X OCCURS 1 TO 5 DEPENDING ON IX VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N1 TO W4
           DISPLAY "N1=" W4
           COMPUTE W4 = N3 * 10000
           DISPLAY "N3=" W4
           COMPUTE W4 = N2 * 100
           DISPLAY "N2=" W4
           DISPLAY "E1=[" E1 "] E3=[" E3 "] E4=[" E4 "]"
           IF E2 = N"1.00"
               DISPLAY "E2=1.00"
           ELSE
               DISPLAY "E2=OTHER"
           END-IF
           IF BL = B"10"
               DISPLAY "BL=10"
           ELSE
               DISPLAY "BL=OTHER"
           END-IF
           DISPLAY "B1=[" B1 "] B2=[" B2 "] J1=[" J1 "]"
           DISPLAY "T1=" T1 (1) T1 (2) T1 (3)
           DISPLAY "T4=" T4 (1) T4 (2) T4 (3)
           DISPLAY "T5=" T5 (2) T5 (3) T5 (4)
           DISPLAY "T6=" T6C (1 2) T6C (2 1) T6C (2 2)
           DISPLAY "IX=" IX
           MOVE 5 TO IX
           DISPLAY "OD=" OD (1) OD (2) OD (3) OD (4) OD (5)
           IF C1-LOW DISPLAY "C1 5 TRUE" ELSE DISPLAY "C1 5 FALSE"
           END-IF
           MOVE 1 TO C1
           IF C1-LOW DISPLAY "C1 1 TRUE" ELSE DISPLAY "C1 1 FALSE"
           END-IF
           MOVE 3 TO C1
           IF C1-LOW DISPLAY "C1 3 TRUE" ELSE DISPLAY "C1 3 FALSE"
           END-IF
           MOVE 4 TO C1
           IF C1-LOW DISPLAY "C1 4 TRUE" ELSE DISPLAY "C1 4 FALSE"
           END-IF
           MOVE 2 TO C1
           SET C1-LOW TO FALSE
           DISPLAY "C1 FALSE=" C1
           IF A1-R DISPLAY "A1 AB IN" ELSE DISPLAY "A1 AB OUT" END-IF
           MOVE "AA" TO A1
           IF A1-R DISPLAY "A1 AA IN" ELSE DISPLAY "A1 AA OUT" END-IF
           MOVE "AZ" TO A1
           IF A1-R DISPLAY "A1 AZ IN" ELSE DISPLAY "A1 AZ OUT" END-IF
           MOVE "BA" TO A1
           IF A1-R DISPLAY "A1 BA IN" ELSE DISPLAY "A1 BA OUT" END-IF
           MOVE "XX" TO A1 E3 J1
           MOVE 5 TO B2
           MOVE 9 TO N2
           INITIALIZE A1 E3 J1 B2 N2 ALL TO VALUE
           COMPUTE W4 = N2 * 100
           DISPLAY "AFTER-INIT A1=" A1 " E3=[" E3 "] J1=[" J1 "] B2=["
               B2 "] N2=" W4
           GOBACK.
       END PROGRAM G2VQ01.
      *>--- test
      *> id: g2-value-ws-report-no-editing
      *> rules: [2002-GR-13.16.61.3-7, 2002-GR-13.16.61.3-8, 2002-SR-13.16.61.2-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Format 1 and 2 VALUE clauses in working storage and format 4
      *> VALUE clauses in a report group, on JUSTIFIED, BLANK WHEN ZERO
      *> and edited items.
      *> WJ1 WJ   §2002:13.16.61.3 GR7 - "initialization is not affected
      *>          by a JUSTIFIED clause": X(4) JUSTIFIED RIGHT VALUE "AB"
      *>          is "AB  " (§2002:14.5.8 GR5, left aligned), for the
      *>          elementary item (format 1) and for each occurrence of
      *>          the format 2 table. Fails if the value is right aligned.
      *> WN       §2002:13.16.61.3 GR7 - 1.5 FROM (1) in 9V99 OCCURS 2 is
      *>          aligned by decimal point (§2002:14.5.8 rule 1a): each
      *>          occurrence times 100 is 150.
      *> WB WZ WB1  §2002:13.16.61.3 GR8 - BLANK WHEN ZERO does not
      *>          blank the initial value: "000" stays 000 and ZERO fills
      *>          ZZ9 with 000 (§2002:8.3.1.2.5.3 GR2b), for format 1 and
      *>          format 2. Fails if the item shows spaces.
      *> WE WE1   §2002:13.16.61.2 SR8 - XX/XX is five positions and
      *>          takes "ABCD" unedited ("ABCD "), elementary and in a
      *>          table; WS1 PIC XX/XX VALUE "AB/CD" with its condition-
      *>          name WS1-OK VALUE "AB/CD" (format 3) is accepted - the
      *>          '/' counts in the size (SR4 size limit not exceeded) -
      *>          and WS1-OK is true for the initial value.
      *> RPT      §2002:13.16.61.3 GR7 and GR8, format 4 - the report
      *>          line holds X(5) JUSTIFIED RIGHT VALUE "AB" left aligned
      *>          in columns 1-5, ZZZ9 BLANK WHEN ZERO VALUE "0000" as
      *>          0000 in columns 8-11, XXBXX VALUE "ABCDE" unedited in
      *>          columns 14-18 and 999 VALUE 7 as 007 in columns 21-23
      *>          (§2002:13.16.61.3 GR18 - the literal is the content of
      *>          the printable item; SR2 and SR4 accepted format 4 legs).
      *>          The line is read back byte by byte so the record length
      *>          of the report file does not matter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VQ02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2vq02.txt".
           SELECT CHK ASSIGN TO "g2vq02.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-I   PIC 99 VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  W4 PIC 9(4).
       01  WJ1 PIC X(4) JUSTIFIED RIGHT VALUE "AB".
       01  WB1 PIC ZZ9 BLANK WHEN ZERO VALUE ZERO.
       01  WE1 PIC XX/XX VALUE "ABCD".
       01  WS1 PIC XX/XX VALUE "AB/CD".
           88 WS1-OK VALUE "AB/CD".
       01  WT.
           05 WB PIC ZZ9 BLANK WHEN ZERO OCCURS 2
                 VALUE "000" FROM (1) TO (2).
           05 WZ PIC ZZ9 BLANK WHEN ZERO OCCURS 2
                 VALUE ZERO FROM (1).
           05 WJ PIC X(4) JUSTIFIED RIGHT OCCURS 2
                 VALUE "AB" FROM (1).
           05 WE PIC XX/XX OCCURS 2 VALUE "ABCD" FROM (1).
           05 WN PIC 9V99 OCCURS 2 VALUE 1.5 FROM (1).
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(5) JUSTIFIED RIGHT VALUE "AB".
           03  COLUMN 8 PIC ZZZ9 BLANK WHEN ZERO VALUE "0000".
           03  COLUMN 14 PIC XXBXX VALUE "ABCDE".
           03  COLUMN 21 PIC 999 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "WJ1=[" WJ1 "] WB1=[" WB1 "] WE1=[" WE1 "]"
           IF WS1-OK DISPLAY "WS1-OK TRUE" ELSE DISPLAY "WS1-OK FALSE"
           END-IF
           DISPLAY "WB=[" WB (1) WB (2) "] WZ=[" WZ (1) WZ (2) "]"
           DISPLAY "WJ=[" WJ (1) WJ (2) "] WE=[" WE (1) WE (2) "]"
           COMPUTE W4 = WN (1) * 100
           DISPLAY "WN1=" W4
           COMPUTE W4 = WN (2) * 100
           DISPLAY "WN2=" W4
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DET
           TERMINATE R1
           CLOSE PRT
           OPEN INPUT CHK
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE CHK
           PERFORM SHOW-LINE
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = X"0A"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D" AND CHK-REC NOT = X"0C"
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               IF WS-LINE NOT = SPACES
                   DISPLAY "RPT=[" WS-LINE (1:WS-I) "]"
               END-IF
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM G2VQ02.
      *>--- test
      *> id: g2-value-sr1-cd-strong
      *> rules: [2002-SR-13.16.61.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR1 - "The subject of the entry shall not be
      *> a strongly-typed group item", reached in the communication
      *> section. CR, a level 1 record under an output CD, is described
      *> with a TYPE clause referencing ST, which specifies the STRONG
      *> phrase, so CR is a strongly-typed group item (§2002:8.5.3) and
      *> it carries a format 1 VALUE. The literal also fails
      *> §2002:13.16.61.2 SR11 (the category of a strongly-typed group is
      *> its type-name, §2002:8.5.2). The compiler also reports COBOL5991
      *> (its reading of §2002:13.16.55.2 SR4 with §2002:A.1.2.2 SR9);
      *> this case does not depend on that diagnostic and pins SR1 by
      *> requiring its own diagnostic, COBOL1703, at the VALUE entry, so
      *> it fails if the SR1 check does not reach CD records.
      *> The communication facility draws the obsolete warning COBOL0903.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V01C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 S1 PIC X(2).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  CR TYPE ST VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr1-f2-strong
      *> rules: [2002-SR-13.16.61.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR1 - "The subject of the entry shall not be
      *> a strongly-typed group item", reached through FORMAT 2 (table).
      *> E is described with a TYPE clause referencing ST, a type
      *> declaration specifying the STRONG phrase, so E is a strongly-
      *> typed group item (§2002:8.5.3, first bullet: "The item is
      *> described with a TYPE clause that references a type
      *> declaration specifying the STRONG phrase"). E carries a format 2
      *> VALUE: SR14 holds (E contains the OCCURS clause) and
      *> §2002:13.16.55.2 SR6 holds (E is subordinate to a type
      *> declaration that includes the STRONG phrase; that is why E sits
      *> inside the STRONG declaration OT). The literal also fails
      *> §2002:13.16.61.2 SR11, because the category of a strongly-typed
      *> group is its type-name (§2002:8.5.2) and no literal or
      *> figurative constant has that category (§2002:14.8.24.2 SR2).
      *> The case pins SR1 by requiring its own diagnostic, COBOL1703, at
      *> the VALUE entry (line 31), so it fails if format
      *> 2 escapes the SR1 check.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V01T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 S1 PIC X(2).
       01  OT TYPEDEF STRONG.
           05 E TYPE ST OCCURS 3 VALUES "AB" FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2-value-sr10-f1-cd
      *> rules: [2002-SR-13.16.61.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR10 - format 1 VALUE on an entry that
      *> contains a REDEFINES
      *> clause, in a record description entry under an output CD
      *> (§2002:A.1.1).
      *> Fails if the compiler accepts the VALUE in the communication
      *> section.
      *> A prohibiting syntax rule: the program shall be refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V10A.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  A.
           05 A1 PIC X(2).
           05 A2 REDEFINES A1 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED".
           STOP RUN.
