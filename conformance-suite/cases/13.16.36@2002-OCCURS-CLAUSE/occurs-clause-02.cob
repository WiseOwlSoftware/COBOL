      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-occurs-report-depending-qualified
      *> rules: [2002-SR-13.16.36.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR2 - "Data-name-1 and data-name-2 may be
      *> qualified." The format 3 (report-writer) OCCURS is written
      *> DEPENDING ON WS-N OF C1; WS-N is declared in C1 (value 2) and
      *> in C2 (value 4), so only the qualifier picks the item.
      *> §2002:13.16.36.3 GR13 - 2 is in the range integer-1 to
      *> (integer-2 - 1) = 1 to 3, so the clause has "the same effect as
      *> an OCCURS clause with no TO or DEPENDING phrases and with an
      *> integer-2 equal to the current value of data-name-1": two
      *> repetitions. GR12a - STEP 4 prints each at "a horizontal
      *> distance integer-3 columns to the right of the preceding
      *> occurrence": CCC at column 1 and column 5, "CCC CCC".
      *> With WS-N OF C2 (4, not in 1 to 3) the group would print all
      *> four, "CCC CCC CCC CCC". The line is read back and shown as its
      *> first 15 positions so trailing padding does not enter the
      *> expectation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCQ3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2occq3.txt".
           SELECT CHK ASSIGN TO "g2occq3.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-RE.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X VALUE "N".
       01  C1.
           05 WS-N PIC 9 VALUE 2.
       01  C2.
           05 WS-N PIC 9 VALUE 4.
       01  WS-I    PIC 999 VALUE 0.
       01  WS-LINE PIC X(200) VALUE SPACES.
       REPORT SECTION.
       RD  R-RE PAGE LIMIT 20 LINES.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) OCCURS 1 TO 4 TIMES
                   DEPENDING ON WS-N OF C1 STEP 4 VALUE "CCC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT
           INITIATE R-RE
           GENERATE DET-A
           TERMINATE R-RE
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
               DISPLAY "[" WS-LINE(1:15) "]"
           END-IF
           MOVE SPACES TO WS-LINE
           MOVE 0 TO WS-I.
       END PROGRAM G2OCCQ3.
      *>--- test
      *> id: pb5658_odo_subscript_not_literal
      *> rules: [2002-SR-13.16.36.2-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - the OCCURS DEPENDING ON subscript is the data-
      *> name N1. WiseOwl COBOL requires each subscript of a clause's
      *> data-name-n to be an integer literal (docs/conformance,
      *> D-CLAUSE-SUBSCRIPT), COBOL7354: the count's place is fixed when
      *> the program is compiled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658O4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT-T.
          05 CNT PIC 9 OCCURS 2.
       01 N1 PIC 9 VALUE 1.
       01 TBL.
          05 E PIC X OCCURS 1 TO 5 DEPENDING ON CNT (N1).
       PROCEDURE DIVISION.
           DISPLAY TBL
           STOP RUN.
      *>--- test
      *> id: pb5658_odo_subscripted_refused
      *> rules: [2002-SR-13.16.36.2-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - COBOL-2014 and COBOL-2023 refuse a subscript
      *> on OCCURS DEPENDING ON data-name-1: "Data-name-1 and data-
      *> name-2 shall not be subscripted."
      *>   cite.py: OK  §2014:13.18.38.2 SR2
      *>   cite.py: OK  §2023:13.18.38.3 SR2
      *> COBOL-85 admits no subscript on a data-name of a general format
      *> unless the format's rules permit it.
      *>   cite.py: OK  §1985:III.2 p69
      *> COBOL-2002 admits it (pb5658_odo_subscripted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658O2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT-T.
          05 CNT PIC 9 OCCURS 2.
       01 N1 PIC 9 VALUE 1.
       01 TBL.
          05 E PIC X OCCURS 1 TO 5 DEPENDING ON CNT (2).
       PROCEDURE DIVISION.
           DISPLAY TBL
           STOP RUN.
      *>--- test
      *> id: pb5658_report_odo_subscripted_refused
      *> rules: [2002-SR-13.16.36.2-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - COBOL-2014 and COBOL-2023 refuse a subscript
      *> on OCCURS DEPENDING ON data-name-1, the report group's
      *> included.
      *>   cite.py: OK  §2014:13.18.38.2 SR2
      *>   cite.py: OK  §2023:13.18.38.3 SR2
      *> COBOL-2002 admits it (pb5658_report_odo_subscripted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "P5658R2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 CNT-T.
          05 CNT PIC 9 OCCURS 2.
       REPORT SECTION.
       RD RPT PAGE LIMIT 20.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "*"
                OCCURS 1 TO 5 DEPENDING ON CNT (2) STEP 2.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPF INITIATE RPT GENERATE DL
           TERMINATE RPT CLOSE RPF
           STOP RUN.
      *>--- test
      *> id: pb5658_report_odo_subscripted
      *> rules: [2002-SR-13.16.36.2-2, 2002-GR-13.16.36.3-7, 2002-SR-8.4.1.2.2-5]
      *> accept: [2002]
      *> portable: unverified
      *> output-file: {name: P5658R1.TXT, expected: pb5658_report_odo_subscripted.exp}
      *>---
      *> kb/Work PB5658 - a report group's OCCURS DEPENDING ON data-
      *> name-1 takes a subscript at COBOL-2002, by the same rule as a
      *> data item's:
      *>   cite.py: OK  §2002:13.16.36.2 SR2
      *> A data-name-n operand is a "User-defined word, including
      *> qualification and subscription if needed".
      *>   cite.py: OK  §2002:5.1.3
      *> A table element reference shall be subscripted, and each
      *> subscript is an integer literal (docs/conformance, D-CLAUSE-
      *> SUBSCRIPT).
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
      *> "The value of the data item referenced by data-name-1
      *> represents the current number of occurrences of the subject of
      *> the entry."
      *>   cite.py: OK  §2002:13.16.36.3 GR7
      *> CNT (2) = 3, so the column repeats three times, STEP 2 apart,
      *> at columns 1, 3 and 5. Fails if CNT (1) = 1 is read: one
      *> asterisk. "each successive occurrence is printed at a
      *> horizontal distance integer-3 columns to the right of the
      *> preceding occurrence."
      *>   cite.py: OK  §2002:13.16.36.3 GR12a
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658R1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "P5658R1.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 CNT-T.
          05 CNT PIC 9 OCCURS 2.
       REPORT SECTION.
       RD RPT PAGE LIMIT 20.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "*"
                OCCURS 1 TO 5 DEPENDING ON CNT (2) STEP 2.
       PROCEDURE DIVISION.
           MOVE 1 TO CNT (1) MOVE 3 TO CNT (2)
           OPEN OUTPUT RPF
           INITIATE RPT
           GENERATE DL
           TERMINATE RPT
           CLOSE RPF
           DISPLAY "OK"
           GOBACK.
       END PROGRAM P5658R1.
      *>--- test
      *> id: pb5658_odo_subscript_out_of_range
      *> rules: [2002-SR-13.16.36.2-2, 2002-GR-8.4.1.2.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - the OCCURS DEPENDING ON subscript is the
      *> literal 3 on a table of 2 occurrences; an occurrence number
      *> past the maximum number of occurrences selects no element.
      *>   cite.py: OK  §2002:8.4.1.2.3 GR2
      *> A literal subscript is known when the program is compiled, so
      *> the reference is refused there (D-CLAUSE-SUBSCRIPT), COBOL7355.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658O3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT-T.
          05 CNT PIC 9 OCCURS 2.
       01 N1 PIC 9 VALUE 1.
       01 TBL.
          05 E PIC X OCCURS 1 TO 5 DEPENDING ON CNT (3).
       PROCEDURE DIVISION.
           DISPLAY TBL
           STOP RUN.
      *>--- test
      *> id: pb5658_odo_subscripted
      *> rules: [2002-SR-13.16.36.2-2, 2002-SR-13.16.36.2-18, 2002-GR-13.16.36.3-7, 2002-GR-13.16.36.3-8, 2002-SR-8.4.1.2.2-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - at COBOL-2002 the OCCURS clause's DEPENDING ON
      *> data-name-1 takes a subscript: its rule says only "Data-name-1
      *> and data-name-2 may be qualified."
      *>   cite.py: OK  §2002:13.16.36.2 SR2
      *> A data-name-n operand is a "User-defined word, including
      *> qualification and subscription if needed".
      *>   cite.py: OK  §2002:5.1.3
      *> A table element reference shall be subscripted, and each
      *> subscript is an integer literal (docs/conformance, D-CLAUSE-
      *> SUBSCRIPT).
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
      *> "The value of the data item referenced by data-name-1
      *> represents the current number of occurrences of the subject of
      *> the entry."
      *>   cite.py: OK  §2002:13.16.36.3 GR7
      *> GR8a: the object outside the group, "only that part of the
      *> table area that is specified by the value of the data item
      *> referenced by data-name-1 at the start of the operation will be
      *> used"; GR8b: inside the group and the group sending, the same
      *> part.
      *>   cite.py: OK  §2002:13.16.36.3 GR8
      *> TBL depends on CNT (2) = 3, so "ABCDE" moved to it keeps ABC;
      *> at CNT (2) = 1 it is A. R2 depends on C (2) = 2 within the
      *> record and before the table (SR18), so R2 sends 1, 2, W and X.
      *> Fails if CNT (1) = 5 or C (1) = 1 is read as the count.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658O1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT-T.
          05 CNT PIC 9 OCCURS 2.
       01 TBL.
          05 E PIC X OCCURS 1 TO 5 DEPENDING ON CNT (2).
       01 R2.
          05 C PIC 9 OCCURS 2.
          05 T2 PIC X OCCURS 1 TO 4 DEPENDING ON C (2).
       01 W PIC X(6).
       01 LEN PIC 9.
       PROCEDURE DIVISION.
           MOVE 5 TO CNT (1) MOVE 3 TO CNT (2)
           MOVE "ABCDE" TO TBL
           MOVE TBL TO W
           MOVE FUNCTION LENGTH (TBL) TO LEN
           DISPLAY "[" W "] " LEN
           MOVE 1 TO CNT (2)
           MOVE TBL TO W
           DISPLAY "[" W "]"
           MOVE 1 TO C (1) MOVE 2 TO C (2)
           MOVE "W" TO T2 (1) MOVE "X" TO T2 (2)
           MOVE R2 TO W
           MOVE FUNCTION LENGTH (R2) TO LEN
           DISPLAY "[" W "] " LEN
           GOBACK.
       END PROGRAM P5658O1.
      *>--- test
      *> id: pb5658_odo_depending_on_the_table_itself
      *> rules: [2002-SR-13.16.36.2-2, 2002-SR-8.4.1.2.2-5, 2002-SR-13.16.36.2-18]
      *> portable: unverified
      *>---
      *> DEPENDING ON names the table's own entry WS-T, unsubscripted.
      *> At COBOL-2002 data-name-1 "may be qualified" and is a
      *> user-defined word "including qualification and subscription
      *> if needed".
      *>   cite.py: OK  §2002:13.16.36.2 SR2
      *>   cite.py: OK  §2002:5.1.3
      *> WS-T is a table element, and a DEPENDING ON operand is none of
      *> the exceptions to "Each table element reference shall be
      *> subscripted", so the refusal is the subscript count, COBOL2270.
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
      *> Subscripted or not, WS-T also lies inside the table's own
      *> bytes, which SR18 forbids; the binder reports the first.
      *>   cite.py: OK  §2002:13.16.36.2 SR18
      *> The 85, 2014 and 2023 refusal of the same program is
      *> cases/13.18.38-OCCURS/pb3510-depending-on-the-table-itself.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658O5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
           05 WS-H.
               10 WS-T OCCURS 1 TO 5 TIMES DEPENDING ON WS-T PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO WS-T (1)
           DISPLAY WS-G
           STOP RUN.
      *>--- test
      *> id: g2-occurs-cd-key-sibling
      *> rules: [2002-SR-13.16.36.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR3 - the first data-name-2 names the OCCURS
      *> entry or an entry subordinate to it. SIB is a sibling of TB in
      *> a record under an OUTPUT CD, so the KEY phrase is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCN3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 REC1.
          05 SIB PIC 9.
          05 TB OCCURS 3 ASCENDING KEY IS SIB.
             10 K1 PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2-occurs-cd-record-tables
      *> rules: [2002-SR-13.16.36.2-3, 2002-SR-13.16.36.2-4, 2002-SR-13.16.36.2-5, 2002-SR-13.16.36.2-6, 2002-SR-13.16.36.2-7, 2002-GR-13.16.36.3-3, 2002-SR-13.16.36.2-9, 2002-SR-13.16.36.2-15, 2002-SR-13.16.36.2-16, 2002-SR-13.16.36.2-18]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Tables in a record description entry under an OUTPUT CD. At 2002
      *> such records are ordinary data description entries (A.1.1.2 sends
      *> them to 13.14), so every OCCURS rule reaches them.
      *> §2002:13.16.36.2 SR3 - key TS is the subject itself; key GK is
      *>   subordinate to TG (A1/A2, B0-B2 run only if both compile).
      *> §2002:13.16.36.2 SR4 - GK sits under group GG, which has no
      *>   OCCURS clause: the permitted form.
      *> §2002:13.16.36.2 SR5 - every KEY data-name is written bare.
      *> §2002:13.16.36.2 SR6 - TS has an OCCURS clause and is a key
      *>   because it is the subject of the entry.
      *> §2002:13.16.36.2 SR7 - XS/XS2 as a subscript, in PERFORM
      *>   VARYING (D1), SEARCH VARYING (D2), SET (D3) and in relation
      *>   conditions (D4, D5).
      *> §2002:13.16.36.3 GR3 - SORT orders TG descending (B0) and TM on
      *>   MK1 then MK2 (C1); SEARCH ALL relies on that order (A1, B1,
      *>   C2) and reports no match (A2, B2). An ascending reading of
      *>   TG prints ABCD and misses B; MK2-major order prints 20 21 19.
      *> §2002:13.16.36.2 SR9 - L7 needs seven subscripts: E1-E3 place
      *>   the one Z at byte 22 of L1(2).
      *> §2002:13.16.36.2 SR15, §2002:13.16.36.2 SR16 and
      *> §2002:13.16.36.2 SR18 - TV OCCURS 0 TO 5 DEPENDING ON integer
      *>   CNT, written before the table: F1-F3 move 2, 0 and 3
      *>   occurrences (§2002:13.16.36.3 GR8, §2002:15.39.3 RV4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCC02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W     PIC 9.
       01 WSUM  PIC 99.
       01 WX    PIC X(5).
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 CDREC.
          05 TS PIC 9 OCCURS 4 ASCENDING KEY IS TS INDEXED BY XS XS2.
          05 TG OCCURS 4 DESCENDING KEY IS GK INDEXED BY XG.
             10 GG.
                15 GK PIC X.
             10 GV PIC X.
          05 TM OCCURS 3 ASCENDING KEY IS MK1 MK2 INDEXED BY XM.
             10 MK1 PIC 9.
             10 MK2 PIC 9.
          05 L1 OCCURS 2.
           10 L2 OCCURS 2.
            15 L3 OCCURS 2.
             20 L4 OCCURS 2.
              25 L5 OCCURS 2.
               30 L6 OCCURS 2.
                35 L7 PIC X OCCURS 2.
          05 CNT PIC 9.
          05 TVG.
             10 TV PIC X OCCURS 0 TO 5 DEPENDING ON CNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO TS(1) MOVE 3 TO TS(2)
           MOVE 5 TO TS(3) MOVE 7 TO TS(4)
           SEARCH ALL TS
               AT END DISPLAY "A1 NONE"
               WHEN TS(XS) = 5
                   SET W TO XS
                   DISPLAY "A1 " W
           END-SEARCH
           SEARCH ALL TS
               AT END DISPLAY "A2 NONE"
               WHEN TS(XS) = 4
                   DISPLAY "A2 FOUND"
           END-SEARCH
           MOVE "B" TO GK(1) MOVE "R" TO GV(1)
           MOVE "D" TO GK(2) MOVE "P" TO GV(2)
           MOVE "A" TO GK(3) MOVE "S" TO GV(3)
           MOVE "C" TO GK(4) MOVE "Q" TO GV(4)
           SORT TG
           DISPLAY "B0 " GK(1) GK(2) GK(3) GK(4) " "
                   GV(1) GV(2) GV(3) GV(4)
           SEARCH ALL TG
               AT END DISPLAY "B1 NONE"
               WHEN GK(XG) = "B"
                   DISPLAY "B1 " GV(XG)
           END-SEARCH
           SEARCH ALL TG
               AT END DISPLAY "B2 NONE"
               WHEN GK(XG) = "E"
                   DISPLAY "B2 FOUND"
           END-SEARCH
           MOVE 2 TO MK1(1) MOVE 1 TO MK2(1)
           MOVE 1 TO MK1(2) MOVE 9 TO MK2(2)
           MOVE 2 TO MK1(3) MOVE 0 TO MK2(3)
           SORT TM
           DISPLAY "C1 " MK1(1) MK2(1) " " MK1(2) MK2(2) " "
                   MK1(3) MK2(3)
           SEARCH ALL TM
               AT END DISPLAY "C2 NONE"
               WHEN MK1(XM) = 2 AND MK2(XM) = 1
                   SET W TO XM
                   DISPLAY "C2 " W
           END-SEARCH
           MOVE 0 TO WSUM
           PERFORM VARYING XS FROM 1 BY 1 UNTIL XS > 4
               ADD TS(XS) TO WSUM
           END-PERFORM
           DISPLAY "D1 " WSUM
           SET XS2 TO 1
           SEARCH TS VARYING XS2
               AT END DISPLAY "D2 NONE"
               WHEN TS(XS2) = 7
                   SET W TO XS2
                   DISPLAY "D2 " W
           END-SEARCH
           SET XS TO 2
           SET XS UP BY 1
           SET W TO XS
           DISPLAY "D3 " W
           IF XS = 3
               DISPLAY "D4 EQ"
           ELSE
               DISPLAY "D4 NE"
           END-IF
           IF XS < XS2
               DISPLAY "D5 LT"
           ELSE
               DISPLAY "D5 GE"
           END-IF
           MOVE SPACES TO L1(1) L1(2)
           MOVE "Z" TO L7(2 1 2 1 2 1 2)
           DISPLAY "E1 " L7(2 1 2 1 2 1 2) "[" L7(1 2 1 2 1 2 1) "]"
           MOVE 0 TO WSUM
           INSPECT L1(1) TALLYING WSUM FOR ALL "Z"
           DISPLAY "E2 " WSUM
           DISPLAY "E3 " L1(2)(22:1)
           MOVE 5 TO CNT
           MOVE "ABCDE" TO TVG
           MOVE 2 TO CNT
           MOVE TVG TO WX
           DISPLAY "F1 [" WX "]"
           MOVE 0 TO CNT
           MOVE TVG TO WX
           DISPLAY "F2 [" WX "]"
           MOVE 3 TO CNT
           MOVE FUNCTION LENGTH(TVG) TO W
           DISPLAY "F3 " W
           GOBACK.
       END PROGRAM G2OCC02.
      *>--- test
      *> id: g2-occurs-cd-key-under-nested-table
      *> rules: [2002-SR-13.16.36.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR4 - a key subordinate to a group within the
      *> table shall not sit under a group that has an OCCURS clause. K
      *> is under G (OCCURS 2) in a record under an OUTPUT CD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCN4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 REC1.
          05 T OCCURS 3 ASCENDING KEY IS K INDEXED BY IX.
             10 G OCCURS 2.
                15 K PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2-occurs-cd-key-subscripted
      *> rules: [2002-SR-13.16.36.2-5]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR5 - data-name-2 is written without the
      *> subscripting normally required. K1(1) in a record under an
      *> OUTPUT CD carries one, so the KEY phrase is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCN5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 REC1.
          05 TB OCCURS 3 ASCENDING KEY IS K1(1).
             10 K1 PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
