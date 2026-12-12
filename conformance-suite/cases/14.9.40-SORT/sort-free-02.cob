*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1175_table_sort_shared_storage
*> rules: [GR-14.9.40.4-18, GR-14.9.40.4-24, FMT-14.9.40.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1175 — THE FORMAT-2 TABLE SORT OF A TABLE THAT HAS NO ARRAY OF ITS OWN: a table inside a REDEFINES
      *> view, a record area shared by several 01s, a BASED record.
      *>
      *> THE RULES, --check validated:
      *>   cite.py --check 14.9.40.4 "The SORT statement sorts the table referenced by data-name-2 and presents the
      *>     sorted table in data-name-2" -> OK §2023:14.9.40.4 GR18
      *>   cite.py --check 14.9.40.4 "The sorted table elements of the table referenced by data-name-2 are placed in
      *>     the table referenced by data-name-2" -> OK §2023:14.9.40.4 GR24
      *>   cite.py --check 13.18.44.4 "Storage association for the subject of the entry starts at the first bit of the
      *>     data item referenced by data-name-2" -> OK §2023:13.18.44.4 GR1
      *> §2023:14.9.40.3 SR13 asks only that data-name-2 "have an OCCURS clause"; no rule excepts a table whose storage is
      *> shared with another description, and GR18/GR24 sort the table and present it in data-name-2, so the sorted
      *> elements ARE the storage the other views read. A compiler that cannot sort such a table must refuse the
      *> source; one that accepts it and aborts at run time (the pre-PB1175 build: COBOL1756, then
      *> NotImplementedCobolFeatureException) has rejected legal source.
      *> The Format-2 SORT is a COBOL-2002 introduction (negative/w70c-pb1174-table-sort-below-2002 pins its refusal at
      *> 85); the shared-storage form takes the same edition.
      *>
      *> WHY EACH LEG CAN FAIL (expected values derived from the rules, not copied from a run):
      *>   1  a REDEFINES view D PIC 9 OCCURS 4 over RAW "3142", ASCENDING     -> RAW reads "1234" through the OTHER view
      *>   2  group elements (NUM PIC 99, LTR PIC X) over "03C01A02B04D":
      *>        ASCENDING KEY NUM -> 01A02B03C04D   (whole elements move, not the keys alone)
      *>        DESCENDING KEY LTR -> 04D03C02B01A
      *>   3  DUPLICATES IN ORDER (GR3 c): "02X01Y02Z01W" ASCENDING NUM -> 01Y01W02X02Z   (equal keys keep their order)
      *>   4  a COMP-3 key table PV PIC S9(3) COMP-3 OCCURS 3 holding 3, -1, 2:
      *>        ASCENDING -> -001 +002 +003 (algebraic value, GR19 -> §2023:8.8.4.2.4 — never the packed bytes' order)
      *>        DESCENDING -> +003 +002 -001
      *>   5  a table nested in another table inside the view: ROW OCCURS 4 / E PIC X OCCURS 3 over "CBAFEDIHGLKJ":
      *>        SORT E(3, ALL) ASCENDING touches ROW 3 only (§2002:14.8.36.2 SR13: ALL is the rightmost subscript) -> CBAFEDGHILKJ
      *>        SORT E(I + 1, ALL) DESCENDING with I = 2 -> ROW 3 again -> CBAFEDIHGLKJ
      *>   6  a record area shared by two 01s of an FD: B's table D2 over A's "3142"  -> A reads "1234"
      *>   7  a BASED record's table BE over BUF "7316", DESCENDING                  -> BUF reads "7631"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1175TS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1175ts.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 A PIC X(4).
       01 B.
          05 D2 PIC 9 OCCURS 4.
       WORKING-STORAGE SECTION.
       01 RAW1 PIC X(4).
       01 V1 REDEFINES RAW1.
          05 D PIC 9 OCCURS 4.
       01 RAW2 PIC X(12).
       01 V2 REDEFINES RAW2.
          05 ENT OCCURS 4.
             10 NUM PIC 99.
             10 LTR PIC X.
       01 RAW3 PIC X(6).
       01 V3 REDEFINES RAW3.
          05 PV PIC S9(3) COMP-3 OCCURS 3.
       01 ED1 PIC +999.
       01 ED2 PIC +999.
       01 ED3 PIC +999.
       01 RAW5 PIC X(12).
       01 V5 REDEFINES RAW5.
          05 ROW OCCURS 4.
             10 E PIC X OCCURS 3.
       01 I PIC 9 VALUE 2.
       01 BUF PIC X(4) VALUE "7316".
       01 BR BASED.
          05 BE PIC 9 OCCURS 4.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "3142" TO RAW1
           SORT D ASCENDING
           DISPLAY "1 " RAW1
           MOVE "03C01A02B04D" TO RAW2
           SORT ENT ASCENDING KEY NUM
           DISPLAY "2a " RAW2
           SORT ENT DESCENDING KEY LTR
           DISPLAY "2b " RAW2
           MOVE "02X01Y02Z01W" TO RAW2
           SORT ENT ASCENDING KEY NUM WITH DUPLICATES IN ORDER
           DISPLAY "3 " RAW2
           MOVE 3 TO PV(1)
           MOVE -1 TO PV(2)
           MOVE 2 TO PV(3)
           SORT PV ASCENDING
           MOVE PV(1) TO ED1
           MOVE PV(2) TO ED2
           MOVE PV(3) TO ED3
           DISPLAY "4a " ED1 ED2 ED3
           SORT PV DESCENDING
           MOVE PV(1) TO ED1
           MOVE PV(2) TO ED2
           MOVE PV(3) TO ED3
           DISPLAY "4b " ED1 ED2 ED3
           MOVE "CBAFEDIHGLKJ" TO RAW5
           SORT E(3, ALL) ASCENDING
           DISPLAY "5a " RAW5
           SORT E(I + 1, ALL) DESCENDING
           DISPLAY "5b " RAW5
           MOVE "3142" TO A
           SORT D2 ASCENDING
           DISPLAY "6 " A
           SET ADDRESS OF BR TO ADDRESS OF BUF
           SORT BE DESCENDING
           DISPLAY "7 " BUF
           GOBACK.
END PROGRAM PB1175TS.
*>--- test
*> id: sort-sd-record-with-managed-slots-refused-2014
*> rules: [GR-14.9.40.4-2, GR-13.18.60.4-9, GR-14.9.32.4-2]
*> portable: unverified
*>---
      *> kb/Work PB4772 - the message-tag half of sort-sd-record-with-managed-slots is introduced by COBOL-2023
      *> (USAGE MESSAGE-TAG, 13.18.60.4 GR9; Annex E.2 item 25), so the SORT over an SD record that holds one is refused
      *> below it, on the tag's own introduction gate; the strongly-typed group and the sort statements are all older.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTSLOTSREFUSED.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "sortslotsr.wrk".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SREC TYPE T-REC.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 SKEY PIC 9(2).
          05 STAG USAGE MESSAGE-TAG.
       01 WS-SRC TYPE T-REC.
       PROCEDURE DIVISION.
       MAIN SECTION.
           SORT SF ON ASCENDING KEY SKEY OF SREC
               INPUT PROCEDURE IS INP
               OUTPUT PROCEDURE IS OUTP.
           STOP RUN.
       INP SECTION.
           MOVE 1 TO SKEY OF WS-SRC
           RELEASE SREC FROM WS-SRC.
       OUTP SECTION.
           RETURN SF AT END CONTINUE END-RETURN.
*>--- test
*> id: sort-using-giving-record-with-managed-slots
*> rules: [GR-14.9.40.4-2, GR-14.9.24.4-7, GR-14.9.24.4-12, GR-13.18.60.4-9, DOC-A.1-212, DOC-A.1-216]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4838 - SORT and MERGE over an SD record that is a strongly-typed group holding a data-pointer and a message-tag
      *> leaf (13.18.60.3 SR14), with USING and GIVING files whose records hold the same leaves.
      *> 14.9.40.4 GR12 b): each USING record "is obtained as if a READ statement ... had been executed" and released; GR15: the
      *> returned records are written to each GIVING file as if a WRITE statement without optional phrases had been executed, in key
      *> order; 14.9.24.4 GR7 and GR12 say the same of MERGE for its USING files and its GIVING file. A record is whole through all
      *> of it, so the pointer a record was written with is the pointer it comes back with, whichever place the key order gives
      *> it - a file carries a pointer and a message tag as the 8-position token of DOC-A.1-216 and DOC-A.1-212, which READ and
      *> RETURN read back as the same reference within the run unit. (cite.py --check OK for 14.9.40.4 and 14.9.24.4.)
      *> Expected: USING IN-F (keys 3, 1, 2) GIVING OUT-F reads back 1 AAAAA, 2 BBBBB, 3 CCCCC with the tag NULL; the SORT with an
      *> OUTPUT PROCEDURE returns the same order and the based item read through each returned pointer; the MERGE of the sorted
      *> M1 (keys 1, 3) and M2 (keys 2, 4) gives 1 to 4 with AAAAA to DDDDD; a SORT of an empty USING file gives an empty
      *> GIVING file (its first READ is at end, status 10); and a record whose pointer eight bytes were not produced by this run
      *> unit crosses the sort byte for byte (the GIVING file holds the same eight bytes) and its pointer is not NULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTUSINGSLOTS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-F ASSIGN TO "sortusing.in"
              ORGANIZATION SEQUENTIAL FILE STATUS FS1.
           SELECT OUT-F ASSIGN TO "sortusing.out"
              ORGANIZATION SEQUENTIAL FILE STATUS FS2.
           SELECT M1-F ASSIGN TO "sortusing.m1"
              ORGANIZATION SEQUENTIAL FILE STATUS FS1.
           SELECT M2-F ASSIGN TO "sortusing.m2"
              ORGANIZATION SEQUENTIAL FILE STATUS FS1.
           SELECT RAW-F ASSIGN TO "sortusing.in"
              ORGANIZATION SEQUENTIAL FILE STATUS FS1.
           SELECT RAW-OUT ASSIGN TO "sortusing.out"
              ORGANIZATION SEQUENTIAL FILE STATUS FS2.
           SELECT SF ASSIGN TO "sortusing.wrk".
       DATA DIVISION.
       FILE SECTION.
       FD IN-F.
       01 IN-REC TYPE T-REC.
       FD OUT-F.
       01 OUT-REC TYPE T-REC.
       FD M1-F.
       01 M1-REC TYPE T-REC.
       FD M2-F.
       01 M2-REC TYPE T-REC.
       FD RAW-F.
       01 RAW-REC.
          05 RAW-KEY PIC X(2).
          05 RAW-PTR PIC X(8).
          05 RAW-TAG PIC X(8).
       FD RAW-OUT.
       01 RAW-OUT-REC PIC X(18).
       SD SF.
       01 SREC TYPE T-REC.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 SKEY PIC 9(2).
          05 SPTR USAGE POINTER.
          05 STAG USAGE MESSAGE-TAG.
       01 WS-A PIC X(5) VALUE "AAAAA".
       01 WS-B PIC X(5) VALUE "BBBBB".
       01 WS-C PIC X(5) VALUE "CCCCC".
       01 WS-D PIC X(5) VALUE "DDDDD".
       01 BX PIC X(5) BASED.
       01 WS-I PIC 9(2).
       01 FS1 PIC XX.
       01 FS2 PIC XX.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M-P.
           OPEN OUTPUT IN-F
           PERFORM VARYING WS-I FROM 3 BY -1 UNTIL WS-I = 0
              MOVE WS-I TO SKEY OF IN-REC
              EVALUATE WS-I
                 WHEN 1 SET SPTR OF IN-REC TO ADDRESS OF WS-A
                 WHEN 2 SET SPTR OF IN-REC TO ADDRESS OF WS-B
                 WHEN 3 SET SPTR OF IN-REC TO ADDRESS OF WS-C
              END-EVALUATE
              SET STAG OF IN-REC TO NULL
              WRITE IN-REC
           END-PERFORM
           CLOSE IN-F
           SORT SF ON ASCENDING KEY SKEY OF SREC
               USING IN-F GIVING OUT-F
           DISPLAY "SORT " FS1 " " FS2
           OPEN INPUT OUT-F
           PERFORM 3 TIMES
              READ OUT-F
              SET ADDRESS OF BX TO SPTR OF OUT-REC
              DISPLAY SKEY OF OUT-REC " " BX
              IF STAG OF OUT-REC = NULL
                 DISPLAY "tag null"
              END-IF
           END-PERFORM
           CLOSE OUT-F
           SORT SF ON DESCENDING KEY SKEY OF SREC
               USING IN-F OUTPUT PROCEDURE IS OUTP
           OPEN OUTPUT M1-F
           MOVE 1 TO SKEY OF M1-REC
           SET SPTR OF M1-REC TO ADDRESS OF WS-A
           WRITE M1-REC
           MOVE 3 TO SKEY OF M1-REC
           SET SPTR OF M1-REC TO ADDRESS OF WS-C
           WRITE M1-REC
           CLOSE M1-F
           OPEN OUTPUT M2-F
           MOVE 2 TO SKEY OF M2-REC
           SET SPTR OF M2-REC TO ADDRESS OF WS-B
           WRITE M2-REC
           MOVE 4 TO SKEY OF M2-REC
           SET SPTR OF M2-REC TO ADDRESS OF WS-D
           WRITE M2-REC
           CLOSE M2-F
           MERGE SF ON ASCENDING KEY SKEY OF SREC
               USING M1-F M2-F GIVING OUT-F
           DISPLAY "MERGE " FS1 " " FS2
           OPEN INPUT OUT-F
           PERFORM 4 TIMES
              READ OUT-F
              SET ADDRESS OF BX TO SPTR OF OUT-REC
              DISPLAY SKEY OF OUT-REC " " BX
           END-PERFORM
           CLOSE OUT-F
           OPEN OUTPUT IN-F
           CLOSE IN-F
           SORT SF ON ASCENDING KEY SKEY OF SREC
               USING IN-F GIVING OUT-F
           OPEN INPUT OUT-F
           READ OUT-F
           DISPLAY "EMPTY " FS2
           CLOSE OUT-F
           OPEN OUTPUT RAW-F
           MOVE "05" TO RAW-KEY
           MOVE X"7F00000000000001" TO RAW-PTR
           MOVE X"0000000000000000" TO RAW-TAG
           WRITE RAW-REC
           CLOSE RAW-F
           SORT SF ON ASCENDING KEY SKEY OF SREC
               USING IN-F GIVING OUT-F
           OPEN INPUT RAW-OUT
           READ RAW-OUT
           IF RAW-OUT-REC = "05" & X"7F00000000000001" & X"0000000000000000"
              DISPLAY "BYTES KEPT"
           END-IF
           CLOSE RAW-OUT
           OPEN INPUT OUT-F
           READ OUT-F
           IF SPTR OF OUT-REC = NULL
              DISPLAY "FOREIGN NULL"
           ELSE
              DISPLAY "FOREIGN NOT NULL"
           END-IF
           CLOSE OUT-F
           GOBACK.
       OUTP SECTION.
           PERFORM 3 TIMES
              RETURN SF AT END EXIT PERFORM END-RETURN
              SET ADDRESS OF BX TO SPTR OF SREC
              DISPLAY SKEY OF SREC " " BX " returned"
           END-PERFORM.
END PROGRAM SORTUSINGSLOTS.
*>--- test
*> id: sort-sd-record-with-managed-slots
*> rules: [GR-14.9.40.4-2, GR-14.9.32.4-2, GR-14.9.34.4-3, GR-14.9.34.4-5, DOC-A.1-212]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4772 - a SORT whose SD record is a strongly-typed group holding a pointer and a message-tag leaf
      *> (13.18.60.3 SR14 admits both only in a strongly-typed group), sorted on another item of the record.
      *> 14.9.32.4 GR2: "The execution of a RELEASE statement causes the record named by record-name-1 to be released to
      *> the initial phase of a sort operation." 14.9.34.4 GR3: the RETURN causes "the next existing record in the file
      *> referenced by file-name-1, as determined by the keys listed in the SORT or MERGE statement, to be made available
      *> in the record area" - the whole record, so the pointer a record was released with is the pointer it returns with,
      *> whichever position the key order gives it. GR5 b): the RETURN INTO phrase then moves "the current record" to
      *> identifier-1, so the receiver holds the same leaves. The message tag is NULL (13.18.63.4 GR4) in every record and
      *> stays NULL. (cite.py --check OK for 14.9.32.4 2) and 14.9.34.4 3).)
      *> The keys 3, 1, 2 are released in that order and come back 1, 2, 3; each returned record's pointer is set to the
      *> item that was addressed when ITS key was released (key 1 -> WS-A, 2 -> WS-B, 3 -> WS-C), which is shown by reading
      *> the based item through the returned pointer, in the record area and in the INTO receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTSLOTS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "sortslots.wrk".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SREC TYPE T-REC.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 SKEY PIC 9(2).
          05 SPTR USAGE POINTER.
          05 STAG USAGE MESSAGE-TAG.
       01 WS-OUT TYPE T-REC.
       01 WS-SRC TYPE T-REC.
       01 WS-A PIC X(5) VALUE "AAAAA".
       01 WS-B PIC X(5) VALUE "BBBBB".
       01 WS-C PIC X(5) VALUE "CCCCC".
       01 BX PIC X(5) BASED.
       01 WS-I PIC 9(2).
       PROCEDURE DIVISION.
       MAIN SECTION.
           SORT SF ON ASCENDING KEY SKEY OF SREC
               INPUT PROCEDURE IS INP
               OUTPUT PROCEDURE IS OUTP.
           GOBACK.
       INP SECTION.
           PERFORM VARYING WS-I FROM 3 BY -1 UNTIL WS-I = 0
              MOVE WS-I TO SKEY OF WS-SRC
              EVALUATE WS-I
                 WHEN 1 SET SPTR OF WS-SRC TO ADDRESS OF WS-A
                 WHEN 2 SET SPTR OF WS-SRC TO ADDRESS OF WS-B
                 WHEN 3 SET SPTR OF WS-SRC TO ADDRESS OF WS-C
              END-EVALUATE
              SET STAG OF WS-SRC TO NULL
              RELEASE SREC FROM WS-SRC
           END-PERFORM.
       OUTP SECTION.
           PERFORM 3 TIMES
              RETURN SF INTO WS-OUT AT END EXIT PERFORM END-RETURN
              SET ADDRESS OF BX TO SPTR OF SREC
              DISPLAY SKEY OF SREC " " BX " area"
              SET ADDRESS OF BX TO SPTR OF WS-OUT
              DISPLAY SKEY OF WS-OUT " " BX " into"
              IF STAG OF SREC = NULL AND STAG OF WS-OUT = NULL
                 DISPLAY "tags null"
              END-IF
           END-PERFORM.
END PROGRAM SORTSLOTS.
*>--- test
*> id: w70c-pb1174-table-sort-below-2002
*> rules: [GR-14.9.40.4-20]
*> portable: unverified
*>---
      *> kb/Work PB1174 — THE EDITION FLOOR OF THE FORMAT-2 TABLE SORT over an OCCURS DEPENDING table.
      *>   cite.py --check 14.9.40.4 "The number of occurrences of table elements referenced by data-name-2 is
      *>     determined by the rules in the OCCURS clause" -> OK §2023:14.9.40.4 GR20
      *> SORT data-name-2 (§2023:14.9.40 Format 2) is a COBOL-2002 introduction: COBOL-85's SORT has only the
      *> file format, so at --std 85 the statement is refused. The data description (an OCCURS DEPENDING table)
      *> is legal COBOL-85; the SORT of it is the one 2002+ construct here. The positive half is
      *> 2002/w70c_pb1174_table_sort_odo_count.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W70CN85S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       01 TBL.
          05 ITM PIC 9(2) OCCURS 1 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 30 TO ITM(1) MOVE 10 TO ITM(2) MOVE 50 TO ITM(3)
           SORT ITM ASCENDING
           DISPLAY ITM(1)
           STOP RUN.
*>--- test
*> id: pb2849_table_sort_carrier_beside_odo_table
*> rules: [GR-14.9.40.4-20, GR-14.9.40.4-24, GR-13.18.38.4-7]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB2849 - THE FORMAT-2 TABLE SORT OF A FIXED TABLE OF VARIABLE-LENGTH CARRIERS IN AN EXTERNAL RECORD
      *> THAT ALSO HOLDS AN OCCURS DEPENDING TABLE.
      *>
      *> THE RULES, --check validated:
      *>   cite.py --check 14.9.40.4 "The sorted table elements of the table referenced by data-name-2 are placed in
      *>     the table referenced by data-name-2." -> OK §2023:14.9.40.4 GR24
      *>   cite.py --check 13.18.38.4 "The value of the data item referenced by data-name-1 represents the current
      *>     number of occurrences of the subject of the entry" -> OK §2023:13.18.38.4 GR7
      *>   cite.py --check 8.5.1.11.2 "behaves in all respects as though it were in fact contiguous with its
      *>     neighbors" -> OK §2023:8.5.1.11.2
      *> The record BR is EXTERNAL, so its variable-length components live apart from its fixed run and each element
      *> of E moves as its component carrier. The record's trailing storage is an OCCURS DEPENDING table T, counted
      *> by N (§2023:13.18.38.3 SR22 makes it the record's last item): the table is NOT part of E's elements, so the sort
      *> must neither carry it nor disturb it, and the carrier of an element must not be cut by the record's count.
      *> (An element itself cannot hold an occurs-depending table: §2023:13.18.38.3 SR1 b.)
      *>
      *> WHY EACH LEG CAN FAIL (expected values derived from the rules, not copied from a run):
      *>   keys 3, 1, 2; the key-3 element holds "THREE" "3" and two EP occurrences (Z Y), the key-1 element "ONE"
      *>   "1" and one (Q), the key-2 element "TWO" "2" and none. The element's contiguous extent is 1 + the two
      *>   dynamic-length items + the table's current capacity (§2023:8.5.1.11.2), so before: 9, 6, 5; after SORT E
      *>   ASCENDING KEY EK the elements are in key order with their own components and capacities: 1ONE1Q (6),
      *>   2TWO2 (5), 3THREE3ZY (9). T keeps its two occurrences "A" "B" and N stays 2.
      *>   EXCEPTION PATH. N = 7 is above integer-2 (4), so the subject T and the items subordinate or superordinate
      *>   to it (BR) would raise EC-BOUND-ODO when referenced (§2023:13.18.38.4 GR7, --check validated:
      *>   cite.py --check 13.18.38.4 "At the time the subject of entry is referenced or any data item subordinate
      *>   or superordinate to the subject of entry is referenced" -> OK §2023:13.18.38.4 GR7). E is a SIBLING of T, neither
      *>   subordinate nor superordinate to it, so under checking SORT E DESCENDING KEY EK with N = 7 raises nothing
      *>   and still sorts, carriers whole: the declarative stays silent (no RAISED line) and the elements read
      *>   3THREE3ZY (9), 2TWO2 (5), 1ONE1Q (6). A regression that applied the record's count bound to a reference
      *>   into BR, or cut the carriers at it, would print RAISED or an unsorted or truncated table. N is put back
      *>   to 2 before T is read, since reading T under N = 7 would itself raise the condition.
       >>TURN EC-BOUND-ODO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2849BO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 EXTERNAL.
       01 BR EXTERNAL.
          05 E OCCURS 3.
             10 EK PIC 9.
             10 ED1 PIC X DYNAMIC LENGTH.
             10 ED2 PIC X DYNAMIC LENGTH.
             10 EP PIC X OCCURS DYNAMIC CAPACITY IN ECAP.
          05 T PIC X OCCURS 1 TO 4 DEPENDING ON N.
       01 I PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-ODO.
       D1P.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS.
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE 2 TO N
           MOVE 3 TO EK OF E(1)
           MOVE 1 TO EK OF E(2)
           MOVE 2 TO EK OF E(3)
           MOVE "THREE" TO ED1(1)
           MOVE "3" TO ED2(1)
           MOVE "Z" TO EP(1, 1)
           MOVE "Y" TO EP(1, 2)
           MOVE "ONE" TO ED1(2)
           MOVE "1" TO ED2(2)
           MOVE "Q" TO EP(2, 1)
           MOVE "TWO" TO ED1(3)
           MOVE "2" TO ED2(3)
           MOVE "A" TO T(1)
           MOVE "B" TO T(2)
           DISPLAY "before"
           PERFORM SHOW
           SORT E ASCENDING KEY EK
           DISPLAY "after"
           PERFORM SHOW
           MOVE 7 TO N
           SORT E DESCENDING KEY EK
           DISPLAY "after N=7"
           PERFORM SHOW-E
           MOVE 2 TO N
           DISPLAY "N " N " T " T(1) T(2)
           GOBACK.
       SHOW.
           PERFORM SHOW-E
           DISPLAY "N " N " T " T(1) T(2).
       SHOW-E.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               DISPLAY "E(" I ") len " FUNCTION LENGTH(E(I)) " " E(I)
           END-PERFORM.
END PROGRAM PB2849BO.
*>--- test
*> id: sort_table_format2
*> rules: [GR-14.9.40.4-23, GR-14.9.40.4-24]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.40 Format 2 — COBOL-2002 table SORT (sort a table in place). The "self-key" form sorts
      *> the elements of an OCCURS table on the elements themselves (ASCENDING/DESCENDING), with no input/
      *> output procedures or files. (Backfill regression test for the landed feature, DEVLOG 353.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTTBL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ITM PIC 9(2) OCCURS 5 TIMES.
       01 I PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 30 TO ITM(1).
           MOVE 10 TO ITM(2).
           MOVE 50 TO ITM(3).
           MOVE 20 TO ITM(4).
           MOVE 40 TO ITM(5).
           SORT ITM ASCENDING.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               DISPLAY "ASC" I "=" ITM(I)
           END-PERFORM.
           SORT ITM DESCENDING.
           DISPLAY "TOP=" ITM(1) " BOT=" ITM(5).
           GOBACK.
END PROGRAM SORTTBL2.
*>--- test
*> id: pb704_sort_duplicates_gr3_arms
*> rules: [GR-14.9.40.4-3]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> kb/Work PB704 - the OTHER TWO ARMS of ISO 14.9.40.4 GR3, the rule the DUPLICATES phrase exists to
      *> buy.  The phrase is ONE grammar rule serving BOTH general formats (14.9.40.2 Format 1 file sort and
      *> Format 2 table sort), so a fix proven only on the arm the defect was reported against is the shape
      *> this codebase reproduces most often; pb704_sort_duplicates_in_order.cob pins GR3 b) (the input
      *> procedure) and this program pins the remaining two.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>   GR3 a) - "The order of the associated input files as specified in the SORT statement.  Within a
      *>            given input file the order is that in which the records are accessed from that file."
      *>            USING names I1 then I2; I1 holds B1 A1, I2 holds B2 A2.  ASCENDING on the one-character
      *>            key (GR8 a): the A group first, and within it I1's A1 before I2's A2; then B1 then B2.
      *>            => USE=A1 A2 B1 B2
      *>   GR3 c) - "The relative order of the contents of these table elements before sorting takes place."
      *>            The table holds B1 A1 B2 A2 in that order; ASCENDING on T-KEY gives the A group first,
      *>            each group keeping its pre-sort relative order.
      *>            => TBL=A1 A2 B1 B2
      *> Without the DUPLICATES phrase GR4 leaves both orders UNDEFINED - which is why a compiler that
      *> rejects the phrase leaves a program no conforming way to ask for either.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB704GR3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I1 ASSIGN TO "pb704gr3a.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I2 ASSIGN TO "pb704gr3b.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT O1 ASSIGN TO "pb704gr3o.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT S1 ASSIGN TO "pb704gr3s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  I1.
       01  I1-REC PIC XX.
       FD  I2.
       01  I2-REC PIC XX.
       FD  O1.
       01  O1-REC PIC XX.
       SD  S1.
       01  S-REC.
           05  S-KEY PIC X.
           05  S-TAG PIC X.
       WORKING-STORAGE SECTION.
       01  W-I    PIC 9 VALUE 0.
       01  W-EOF  PIC X VALUE "N".
       01  W-SEED.
           05  FILLER PIC XX VALUE "B1".
           05  FILLER PIC XX VALUE "A1".
           05  FILLER PIC XX VALUE "B2".
           05  FILLER PIC XX VALUE "A2".
       01  W-SEED-R REDEFINES W-SEED.
           05  W-PAIR PIC XX OCCURS 4 TIMES.
       01  W-TBL.
           05  W-ELEM OCCURS 4 TIMES.
               10  T-KEY PIC X.
               10  T-TAG PIC X.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT I1
           MOVE W-PAIR (1) TO I1-REC WRITE I1-REC
           MOVE W-PAIR (2) TO I1-REC WRITE I1-REC
           CLOSE I1
           OPEN OUTPUT I2
           MOVE W-PAIR (3) TO I2-REC WRITE I2-REC
           MOVE W-PAIR (4) TO I2-REC WRITE I2-REC
           CLOSE I2
           SORT S1 ON ASCENDING KEY S-KEY
               WITH DUPLICATES IN ORDER
               USING I1 I2 GIVING O1
           OPEN INPUT O1
           MOVE "N" TO W-EOF
           PERFORM UNTIL W-EOF = "Y"
               READ O1 AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY "USE=" O1-REC
               END-READ
           END-PERFORM
           CLOSE O1
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 4
               MOVE W-PAIR (W-I) TO W-ELEM (W-I)
           END-PERFORM
           SORT W-ELEM ON ASCENDING KEY T-KEY
               WITH DUPLICATES IN ORDER
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 4
               DISPLAY "TBL=" W-ELEM (W-I)
           END-PERFORM
           DISPLAY "DONE"
           GOBACK.
END PROGRAM PB704GR3.
*>--- test
*> id: pb704_sort_duplicates_in_order_2023
*> rules: [GR-14.9.40.4-3]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> kb/Work PB704 - `SORT ... WITH DUPLICATES IN ORDER` (ISO 14.9.40.2). ORDER is the phrase's own
      *> word, not a name: it rode `cobolWord`, and the 8.9 funnel - which screens every IDENTIFIER
      *> occurrence POSITION-BLIND - answered `'ORDER' is a reserved word ... and cannot be used as a
      *> user-defined word` at every edition from 2002 (8.9 reserves ORDER since 2002). The phrase is the
      *> ONLY way a program can demand 14.9.40.4 GR3's defined order for records equal on every key, so the
      *> workaround was a program whose result GR4 leaves UNDEFINED. ORDER is now a lexer token with a
      *> cobol-words.json nameSlot row (the FORMAT precedent), so the phrase parses at every edition and
      *> `01 ORDER PIC X.` still draws COBOL0901 at 2002+.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>   14.9.40.4 GR8 a) - ASCENDING, so the record with the LOWER key is returned first: every A
      *>                      before every B.
      *>   14.9.40.4 GR3 b) - among records whose key data items are all equal, the order of return is
      *>                      "the order in which these records are released by an input procedure".
      *>                      IN-PROC releases B1 A1 B2 A2 B3 A3, so the A group returns A1 A2 A3 and the
      *>                      B group B1 B2 B3.
      *> Hence OUT=A1 A2 A3 B1 B2 B3, then DONE. Without the DUPLICATES phrase GR4 makes that order
      *> undefined, which is exactly what this phrase buys and what the rejection took away.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB704DUP23.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-FILE ASSIGN TO "pb704dup23.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S-FILE.
       01  S-REC.
           05  S-KEY PIC X.
           05  S-TAG PIC X.
       WORKING-STORAGE SECTION.
       01  W-I   PIC 9 VALUE 0.
       01  W-EOF PIC X VALUE "N".
       01  W-SRC.
           05  FILLER PIC XX VALUE "B1".
           05  FILLER PIC XX VALUE "A1".
           05  FILLER PIC XX VALUE "B2".
           05  FILLER PIC XX VALUE "A2".
           05  FILLER PIC XX VALUE "B3".
           05  FILLER PIC XX VALUE "A3".
       01  W-SRC-R REDEFINES W-SRC.
           05  W-PAIR PIC XX OCCURS 6 TIMES.
       PROCEDURE DIVISION.
       MAIN-SECT SECTION.
       MAIN.
           SORT S-FILE ON ASCENDING KEY S-KEY
               WITH DUPLICATES IN ORDER
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "DONE".
           GOBACK.
       IN-PROC SECTION.
       IN-P.
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 6
               MOVE W-PAIR (W-I) TO S-REC
               RELEASE S-REC
           END-PERFORM.
       OUT-PROC SECTION.
       OUT-P.
           PERFORM UNTIL W-EOF = "Y"
               RETURN S-FILE AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY "OUT=" S-REC
               END-RETURN
           END-PERFORM.
END PROGRAM PB704DUP23.
*>--- test
*> id: l1c29_sort_assign_using_at_sort
*> rules: [GR-14.9.40.4-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.40.4 GR6 — SORT associates USING/GIVING files at the SORT (§2023:12.4.5.3 GR3b
      *> Rule (§2023:14.9.40.4 GR6): "Additional rules affecting the execution of
      *> the SORT statement are given in 12.4.5, File control entry, General
      *> rules 3 and 4."
      *> cite.py --check 14.9.40.4 "Additional rules affecting the execution
      *>   of the SORT statement are given in 12.4.5" -> OK  §2023:14.9.40.4 GR6
      *> §2023:12.4.5.3 GR3: "The association occurs at the time of execution of
      *> an OPEN, SORT, or MERGE statement that referenced file-name-1"
      *> cite.py --check 12.4.5.3 "The association occurs at the time of
      *>   execution of an OPEN, SORT, or MERGE statement that referenced
      *>   file-name-1" -> OK  §2023:12.4.5.3 GR3
      *> §2023:12.4.5.3 GR3b: "... associated with a physical file identified
      *> by the content of the data item referenced by data-name-1 in the
      *> runtime element that executes the OPEN, SORT, or MERGE statement"
      *> cite.py --check 12.4.5.3 "is associated with a physical file
      *>   identified by the content of the data item referenced by
      *>   data-name-1 in the runtime element that executes the OPEN, SORT,
      *>   or MERGE statement" -> OK  §2023:12.4.5.3 GR3b
      *> GR4 (content meaning) is the documented choice DOC-A.1-73 in
      *> docs/CONFORMANCE.md: the content with spaces removed is the target,
      *> and a target containing "." is used verbatim.
      *> Edition: ASSIGN USING (dynamic file assignment, §2023:9.1.21) is a 2002
      *> introduction; ISO_COBOL_2023.md itself does not date it, and the edge
      *> is derived from GnuCOBOL's per-standard dialect files (constructs
      *> row assign-using-2002, VCR row 7.27; kb/Work PB746).
      *> Setup: both connectors are last OPENed on a DIFFERENT file than
      *> the one named at the SORT: FI last opened l1c29b-1.dat (Z1,Y1),
      *> FO last opened l1c29b-q.dat (QQ). Before the SORT the names are
      *> set to l1c29b-2.dat (B2,A2) and l1c29b-o.dat (holding STALE).
      *> Derivation:
      *>  GR3 b): the SORT reads l1c29b-2.dat and writes l1c29b-o.dat, so
      *>  l1c29b-o.dat holds B2,A2 sorted ascending on the first byte:
      *>  "OUT-O A2", "OUT-O B2" (STALE is replaced: the implicit OPEN
      *>  OUTPUT of GIVING recreates the file). l1c29b-q.dat is untouched:
      *>  "OUT-Q QQ". An implementation associating at the last OPEN would
      *>  print Y1/Z1 and/or a changed Q file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C29B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FI ASSIGN USING FI-NAME
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FI-ST.
           SELECT FO ASSIGN USING FO-NAME
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FO-ST.
           SELECT SF ASSIGN TO "L1C29B.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  FI.
       01  FI-REC PIC X(2).
       FD  FO.
       01  FO-REC PIC X(5).
       SD  SF.
       01  SR.
           05 SK PIC X(1).
           05 SV PIC X(4).
       WORKING-STORAGE SECTION.
       01  FI-NAME PIC X(20) VALUE SPACES.
       01  FO-NAME PIC X(20) VALUE SPACES.
       01  FI-ST   PIC XX.
       01  FO-ST   PIC XX.
       01  EOF-FLAG PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "l1c29b-2.dat" TO FI-NAME.
           OPEN OUTPUT FI.
           MOVE "B2" TO FI-REC. WRITE FI-REC.
           MOVE "A2" TO FI-REC. WRITE FI-REC.
           CLOSE FI.
           MOVE "l1c29b-1.dat" TO FI-NAME.
           OPEN OUTPUT FI.
           MOVE "Z1" TO FI-REC. WRITE FI-REC.
           MOVE "Y1" TO FI-REC. WRITE FI-REC.
           CLOSE FI.
           MOVE "l1c29b-o.dat" TO FO-NAME.
           OPEN OUTPUT FO.
           MOVE "STALE" TO FO-REC. WRITE FO-REC.
           CLOSE FO.
           MOVE "l1c29b-q.dat" TO FO-NAME.
           OPEN OUTPUT FO.
           MOVE "QQ" TO FO-REC. WRITE FO-REC.
           CLOSE FO.
           MOVE "l1c29b-2.dat" TO FI-NAME.
           MOVE "l1c29b-o.dat" TO FO-NAME.
           SORT SF ON ASCENDING KEY SK
               USING FI
               GIVING FO.
           OPEN INPUT FO.
           MOVE "N" TO EOF-FLAG.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ FO
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "OUT-O " FO-REC
               END-READ
           END-PERFORM.
           CLOSE FO.
           MOVE "l1c29b-q.dat" TO FO-NAME.
           OPEN INPUT FO.
           MOVE "N" TO EOF-FLAG.
           PERFORM UNTIL EOF-FLAG = "Y"
               READ FO
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "OUT-Q " FO-REC
               END-READ
           END-PERFORM.
           CLOSE FO.
           DISPLAY "END".
           GOBACK.
END PROGRAM L1C29B.
*>--- test
*> id: pb5612_sort_file_open_fatal_by_edition
*> rules: [GR-14.9.40.4-9]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB5612, VCR row 7.133 (DialectBehavior.SortMergeStatementDisposesItsFatalConditions).
      *> 2023 -- §2023:14.6.13.1.3 GR2 (cite.py --check): "If the executed statement is a MERGE or SORT
      *> statement, then the rules for those statements apply."  The verb's rule here says the statement
      *> terminates, so after the declarative the run unit CONTINUES after the statement.
      *> 2014 and 2002 -- §2014:14.6.12.1.2 item 2 and §2002:14.5.12.1.2 GR2 (cite.py --check): "If execution of the
      *> declarative completes normally the execution of the run unit is terminated abnormally"; neither edition
      *> has an item for a MERGE or SORT statement, so the statement is not a special case.
      *> Per edition: .out is the 2023 output; .2014.out ends at the declarative (the run unit is
      *> terminated abnormally; its stderr and exit status are not compared).
      *> The SORT names G-OUT as its GIVING file while the program holds it open:
      *> §2023:14.9.40.4 GR9 (§2002:14.8.36.3 GR8a is the same rule; cite.py --check): "the
      *> EC-SORT-MERGE-FILE-OPEN exception condition is set to exist".  Fatal; checking is on.
      *> Expected: "DECL=EC-SORT-MERGE-FILE-OPEN" at every edition; "AFTER-SORT GS=00" only at 2023
      *> (the open GIVING file was never touched, so its FILE STATUS is still the program's own OPEN's '00').
      >>TURN EC-SORT-MERGE-FILE-OPEN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5612SFO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G-OUT ASSIGN TO "pb5612sfo-g.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS GS.
           SELECT SF ASSIGN TO "pb5612sfo-f.srt".
       DATA DIVISION.
       FILE SECTION.
       FD G-OUT.
       01 G-REC PIC X(3).
       SD SF.
       01 SF-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 GS    PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-V SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-FILE-OPEN.
       D-V-P.
           DISPLAY "DECL=" FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT G-OUT.
           SORT SF ON ASCENDING KEY SF-REC
               INPUT PROCEDURE IS FEED GIVING G-OUT.
           DISPLAY "AFTER-SORT GS=" GS.
           GOBACK.
       FEED.
           MOVE "QQQ" TO SF-REC.
           RELEASE SF-REC.
END PROGRAM PB5612SFO.
*>--- test
*> id: l1c29-sort-collating-for-alnum-national
*> rules: [SR-14.9.40.3-1]
*> portable: unverified
*>---
      *> ISO §2023:14.9.40.3 SR1 — FOR ALPHANUMERIC IS names a FOR NATIONAL alphabet
      *> Rule: "Alphabet-name-1 shall reference an alphabet that defines an
      *> alphanumeric collating sequence."
      *> cite.py --check 14.9.40.3 "Alphabet-name-1 shall reference an
      *>   alphabet that defines an alphanumeric collating sequence"
      *>   -> OK  §2023:14.9.40.3 SR1  (Syntax rules)
      *> §2023:12.3.7.4 GR7b -> OK  §2023:12.3.7.4 GR7: a FOR NATIONAL alphabet's
      *> collating sequence is national. The FOR ALPHANUMERIC operand is
      *> alphabet-name-1 (§2023:14.9.40.2 Format 1), so SR1 is violated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C29D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET N-NAT FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT UF ASSIGN TO "L1C29DI.DAT".
           SELECT GF ASSIGN TO "L1C29DO.DAT".
           SELECT SF ASSIGN TO "L1C29DS.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  UF.
       01  UF-REC PIC X(4).
       FD  GF.
       01  GF-REC PIC X(4).
       SD  SF.
       01  SR.
           05 SK PIC X(1).
           05 SV PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SF ON ASCENDING KEY SK
               COLLATING SEQUENCE FOR ALPHANUMERIC IS N-NAT
               USING UF
               GIVING GF.
           STOP RUN.
