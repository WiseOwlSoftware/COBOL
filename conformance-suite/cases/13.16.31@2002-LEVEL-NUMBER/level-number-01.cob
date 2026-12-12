      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-fmt-cd-record-data-clauses
      *> rules: [2002-FMT-13.16.27.1, 2002-FMT-13.16.30.1, 2002-FMT-13.16.31.1, 2002-FMT-13.16.36.1, 2002-FMT-13.16.38.1, 2002-FMT-13.16.42.1, 2002-FMT-13.16.43.1, 2002-FMT-13.16.47.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> The general formats of eight data description clauses written
      *> in a record description entry after an OUTPUT CD entry. At
      *> 2002 such entries are ordinary data description entries: "may
      *> be implicitly redefined by user-specified record description
      *> entries" (§2002:A.1.1.2). The program must compile and every
      *> line must show the clause took effect (the 66-level and the
      *> working-storage tables are the format's other placements).
      *> §2002:13.16.31 / §2002:13.16.31.2 SR2 - level-numbers 01, 05,
      *>   5 (SR3), 10, 66 and 88 head the CD record's entries.
      *> §2002:13.16.30 - JUSTIFIED RIGHT and JUST: "AB" into X(5)
      *>   gives "   AB" (§2002:13.16.30.3 GR2); "WXYZABCD" into X(5)
      *>   JUST gives "ZABCD" (GR1, leftmost truncated).
      *> §2002:13.16.36.1 - format 1 (ASCENDING KEY IS, INDEXED BY) and
      *>   format 2 (TO ... DEPENDING ON, DESCENDING KEY, INDEXED) in
      *>   the CD record and in working-storage; SEARCH ALL finds each
      *>   key; LENGTH of the ODO group follows WN (§2002:15.39.3
      *>   RV4b): 02 then 03.
      *> §2002:13.16.42.1 - 05 R2 REDEFINES R1 (level 1 is barred in
      *>   the communication section, §2002:13.16.42.2 SR4): "1234"
      *>   plus 1 through R2 gives 1235.
      *> §2002:13.16.27.1 - GROUP-USAGE IS BIT and GROUP-USAGE NATIONAL:
      *>   LENGTH 08 boolean positions (§2002:15.39.3 RV1) and 02
      *>   national character positions (RV2).
      *> §2002:13.16.47.1 - SAME AS WT: subordinates WT-A/WT-B exist
      *>   under SA (§2002:13.16.47.3 GR1): QQ07, LENGTH 04.
      *> §2002:13.16.38.1 - format 1 PIC / PICTURE IS; format 2 LOCALE
      *>   SIZE 2 and LOCALE IS FR SIZE IS 6: LENGTH is integer-1
      *>   (§2002:13.16.38.3 GR16), 02 and 06.
      *> §2002:13.16.43.1 - 66 RENAMES ... THRU and THROUGH (GR2, an
      *>   alphanumeric group over the range) and RENAMES alone (GR1).
      *> Locale-edited content is never displayed (locale-dependent).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FMT01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr-FR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WT.
           05 WT-A PIC X(2).
           05 WT-B PIC 9(2).
       01  WN   PIC 9 VALUE 2.
       01  WLEN PIC 99.
       01  WIX  PIC 9.
       01  WTAB.
           05 WE OCCURS 3 TIMES ASCENDING KEY IS WK INDEXED BY WX.
              10 WK PIC 9.
       01  WODO.
           05 WD OCCURS 1 TO 4 TIMES DEPENDING ON WN
                 DESCENDING WDK INDEXED WY.
              10 WDK PIC 9.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  REC1.
           05 J1 PIC X(5) JUSTIFIED RIGHT.
           05 J2 PIC X(5) JUST.
           05 T1 OCCURS 3 TIMES ASCENDING KEY IS T1K INDEXED BY X1.
              10 T1K PIC 9.
           05 R1 PIC X(4).
           05 R2 REDEFINES R1 PIC 9(4).
           05 GB GROUP-USAGE IS BIT.
              10 B1 PIC 1(4).
              10 B2 PIC 1(4).
           05 GN GROUP-USAGE NATIONAL.
              10 N1 PIC N(2).
           05 SA SAME AS WT.
           05 Q1 PIC $9 LOCALE SIZE 2.
           05 Q2 PICTURE IS ZZ9 LOCALE IS FR SIZE IS 6.
           05 P1 PICTURE IS 9(3).
           05 P2 PIC X(3).
           5  C1 PIC 9.
              88 C1-ONE VALUE 1.
           05 T2 OCCURS 1 TO 4 TIMES DEPENDING ON WN
                 DESCENDING KEY T2K INDEXED BY X2.
              10 T2K PIC 9.
       66  RN1 RENAMES J1 THRU J2.
       66  RN2 RENAMES R1.
       66  RN3 RENAMES P1 THROUGH P2.
       PROCEDURE DIVISION.
           MOVE "AB" TO J1
           MOVE "WXYZABCD" TO J2
           DISPLAY "J1=[" J1 "] J2=[" J2 "]"
           DISPLAY "RN1=[" RN1 "]"
           MOVE 1 TO T1K(1) MOVE 2 TO T1K(2) MOVE 3 TO T1K(3)
           SEARCH ALL T1 AT END DISPLAY "T1 NOT FOUND"
               WHEN T1K(X1) = 2
                   SET WIX TO X1
                   DISPLAY "T1 FOUND AT " WIX
           END-SEARCH
           MOVE "1234" TO R1
           ADD 1 TO R2
           DISPLAY "R2=" R2 " RN2=" RN2
           MOVE B"1010" TO B1 MOVE B"0110" TO B2
           IF GB = B"10100110" DISPLAY "GB=10100110"
           ELSE DISPLAY "GB=BAD" END-IF
           MOVE FUNCTION LENGTH(GB) TO WLEN
           DISPLAY "GBLEN=" WLEN
           MOVE N"XY" TO N1
           MOVE FUNCTION LENGTH(GN) TO WLEN
           DISPLAY "GNLEN=" WLEN
           MOVE "QQ" TO WT-A OF SA MOVE 7 TO WT-B OF SA
           DISPLAY "SA=" WT-A OF SA WT-B OF SA
           MOVE FUNCTION LENGTH(SA) TO WLEN
           DISPLAY "SALEN=" WLEN
           MOVE FUNCTION LENGTH(Q1) TO WLEN
           DISPLAY "Q1LEN=" WLEN
           MOVE FUNCTION LENGTH(Q2) TO WLEN
           DISPLAY "Q2LEN=" WLEN
           MOVE 125 TO P1 MOVE "XYZ" TO P2
           DISPLAY "RN3=[" RN3 "]"
           MOVE 1 TO C1
           IF C1-ONE DISPLAY "C1-ONE" ELSE DISPLAY "C1-NOT" END-IF
           MOVE 9 TO T2K(1) MOVE 8 TO T2K(2)
           SEARCH ALL T2 AT END DISPLAY "T2 NOT FOUND"
               WHEN T2K(X2) = 8
                   SET WIX TO X2
                   DISPLAY "T2 FOUND AT " WIX
           END-SEARCH
           MOVE 1 TO WK(1) MOVE 2 TO WK(2) MOVE 3 TO WK(3)
           SEARCH ALL WE AT END DISPLAY "WE NOT FOUND"
               WHEN WK(WX) = 3
                   SET WIX TO WX
                   DISPLAY "WE FOUND AT " WIX
           END-SEARCH
           MOVE 7 TO WDK(1) MOVE 4 TO WDK(2)
           SEARCH ALL WD AT END DISPLAY "WD NOT FOUND"
               WHEN WDK(WY) = 4
                   SET WIX TO WY
                   DISPLAY "WD FOUND AT " WIX
           END-SEARCH
           MOVE FUNCTION LENGTH(WODO) TO WLEN
           DISPLAY "WODOLEN=" WLEN
           MOVE 3 TO WN
           MOVE FUNCTION LENGTH(WODO) TO WLEN
           DISPLAY "WODOLEN=" WLEN
           GOBACK.
       END PROGRAM G2FMT01.
      *>--- test
      *> id: g2-lvl-cd-first-entry-not-01
      *> rules: [2002-GR-13.16.31.3-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.31.3 GR1 - "The level-number 1 identifies the first
      *> entry in each record description or report group." The record
      *> description that follows an OUTPUT CD opens with a level-05
      *> entry, which cannot identify the first entry of a record, so
      *> the entry is refused. The CD carries a TEXT LENGTH clause so
      *> that §2002:A.1.2.2 SR8 (a CD with none of its optional clauses
      *> shall be followed by a level 01 entry) does not apply: only
      *> the GR1 record-structure rule refuses the 05 entry. This
      *> refusal stands beside the accepted case g2-lvl-cd-records.
      *> Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LVLN1.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT TEXT LENGTH IS COUT-TL.
       05  R1 PIC X(23).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2-lvl-cd-records
      *> rules: [2002-GR-13.16.31.3-1, 2002-GR-13.16.31.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Three level-1 record description entries follow an OUTPUT CD
      *> (the CD facility draws obsolete warning COBOL0903).
      *> §2002:13.16.31.3 GR1 - "The level-number 1 identifies the first
      *> entry in each record description or report group." Each 01
      *> opens its own record: R1 is F1 + F2 = 5 + 18 = 23 positions,
      *> R2 is 3 and R3 is 4 (line LEN). Fails if a later 01 is folded
      *> into the record before it.
      *> §2002:13.16.31.3 GR3 - "Multiple level 1 entries subordinate to
      *> a CD, FD, or SD entry represent implicit redefinitions of the
      *> same area" (and §2002:A.1.2.2 SR9: they "implicitly redefine
      *> the record area established by the output CD entry"). All three
      *> start at the first position of one area:
      *> MOVE "ABCDEFGHIJ" TO R1 sets R1 to ABCDEFGHIJ and 13 spaces,
      *> so R2 = ABC, F1 = ABCDE, R3 = ABCD;
      *> MOVE "XY" TO R2 sets its 3 positions to "XY ", so R1 becomes
      *> "XY DEFGHIJ" and 13 spaces and R3 = "XY D".
      *> Fails if any record has an area of its own.
      *> The lengths are moved to PIC 99 items before DISPLAY so the
      *> implementor-defined DISPLAY form of an integer function
      *> (§2002:14.8.10.3 GR1) does not enter the expectation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LVL03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-L1 PIC 99.
       01  WS-L2 PIC 99.
       01  WS-L3 PIC 99.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT.
       01  R1.
           05 F1 PIC X(5).
           05 F2 PIC X(18).
       01  R2 PIC X(3).
       01  R3.
           05 G3 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LENGTH(R1) TO WS-L1
           MOVE FUNCTION LENGTH(R2) TO WS-L2
           MOVE FUNCTION LENGTH(R3) TO WS-L3
           DISPLAY "LEN R1 " WS-L1 " R2 " WS-L2 " R3 " WS-L3
           MOVE "ABCDEFGHIJ" TO R1
           DISPLAY "R2=[" R2 "] F1=[" F1 "] R3=[" R3 "]"
           MOVE "XY" TO R2
           DISPLAY "R1=[" R1 "]"
           DISPLAY "R3=[" R3 "]"
           GOBACK.
       END PROGRAM G2LVL03.
      *>--- test
      *> id: g2-lvl-rd-groups-own-area
      *> rules: [2002-GR-13.16.31.3-1, 2002-GR-13.16.31.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.31.3 GR3 - "Multiple level 1 entries subordinate to
      *> a report description entry do not represent implicit
      *> redefinitions of the same area." §2002:13.16.31.3 GR1 - "The
      *> level-number 1 identifies the first entry in each record
      *> description or report group": DA and DB are two report groups
      *> of one RD, each opened by its own level-1 entry.
      *> DA prints AAAAA at column 1 and DB prints BBB at column 1, each
      *> from its own VALUE. GENERATE DA, DB, DA prints three lines:
      *> AAAAA, BBB, AAAAA. Fails if DB shares DA's area (the third line
      *> would carry DB's BBB over DA's content, e.g. BBBAA) or if a
      *> group is not a group of its own.
      *> The report file is read back one byte at a time; each line is
      *> shown as its first 10 positions so the trailing padding of a
      *> printed line does not enter the expectation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LVL04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2lvl04.txt".
           SELECT CHK ASSIGN TO "g2lvl04.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-I    PIC 999 VALUE 0.
       01  WS-LINE PIC X(200) VALUE SPACES.
       REPORT SECTION.
       RD  RPT PAGE LIMIT 20 LINES.
       01  DA TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(5) VALUE "AAAAA".
       01  DB TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT
           INITIATE RPT
           GENERATE DA
           GENERATE DB
           GENERATE DA
           TERMINATE RPT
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
               IF CHK-REC NOT = X"0D" AND WS-I < 200
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE(1:10) "]"
           END-IF
           MOVE SPACES TO WS-LINE
           MOVE 0 TO WS-I.
       END PROGRAM G2LVL04.
      *>--- test
      *> id: g2-lvl-cd-entry-without-level
      *> rules: [2002-SR-13.16.31.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.31.2 SR1 - "A level-number is required as the first
      *> element in each data description or screen description entry."
      *> A record description entry after a CD (a data description
      *> entry, §2002:A.1.1) written with no level-number. Accepting it
      *> fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LVL01.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
           CDREC PIC X(10).
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-lvl-cd-level-77
      *> rules: [2002-SR-13.16.31.2-2]
      *> portable: unverified
      *>---
      *> §2002:13.16.31.2 SR2 - "Data description entries subordinate to
      *> a CD, FD, or SD entry shall have level-numbers with the values
      *> 66, 88, or 1 through 49." BAD is written at level 77 among the
      *> record description entries of an OUTPUT CD, so the entry is
      *> refused. Accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2LVLN2.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT.
       01  R1 PIC X(23).
       77  BAD PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
