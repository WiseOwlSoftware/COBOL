*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1139-sort-in-inverted-sort-procedure
*> rules: [SR-14.9.40.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1139 (and PB812) - THE PROCEDURE RANGE IS ASKED OF THE TEXT, NOT OF A NUMERIC INTERVAL.
      *>   cite.py --check 14.9.40.3 "A SORT statement shall not appear in imperative-statement-1 of an
      *>     exception-checking PERFORM statement, in an input or output procedure, or in a declarative procedure."
      *>     -> OK §2023:14.9.40.3 SR3
      *> INPUT PROCEDURE IS B1 THRU A1 names an INVERTED range (A1 stands before B1; §2023:14.9.28.4 GR6 permits it). The
      *> file SORT written in A1 is in the input procedure; a Start..End interval over the pcs is empty for this pair,
      *> which is how the statement escaped the ban. PcRange.Spans is the one lexical membership test.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139D.tmp".
           SELECT SW2 ASSIGN TO "PB1139Ds2.tmp".
           SELECT F1 ASSIGN TO "PB1139D1.dat".
           SELECT F2 ASSIGN TO "PB1139D2.dat".
           SELECT F3 ASSIGN TO "PB1139D3.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X(4).
       SD SW2.
       01 SR2.
          05 SK2 PIC X(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS B1 THRU A1
               GIVING F3
           STOP RUN.
       A1.
           SORT SW2 ASCENDING KEY SK2 USING F1 GIVING F2.
       B1.
           CONTINUE.
*>--- test
*> id: pb1139-sort-in-sort-procedure
*> rules: [SR-14.9.40.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1139 - A FILE SORT IN THE INPUT PROCEDURE OF ANOTHER FILE SORT IS REFUSED.
      *>   cite.py --check 14.9.40.3 "A SORT statement shall not appear in imperative-statement-1 of an
      *>     exception-checking PERFORM statement, in an input or output procedure, or in a declarative procedure."
      *>     -> OK §2023:14.9.40.3 SR3
      *> No check asked the procedure ranges about a SORT (only MERGE and COMMIT/ROLLBACK, and only from 2023), so the
      *> statement compiled clean. SR3 is a COBOL-2023 rule: 2002 and 2014 let a SORT "appear anywhere in the procedure
      *> division except" the declarative portion, and 1985 forbids only executing one there (kb/Work PB5274).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139C.tmp".
           SELECT SW2 ASSIGN TO "PB1139Cs2.tmp".
           SELECT F1 ASSIGN TO "PB1139C1.dat".
           SELECT F2 ASSIGN TO "PB1139C2.dat".
           SELECT F3 ASSIGN TO "PB1139C3.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X(4).
       SD SW2.
       01 SR2.
          05 SK2 PIC X(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS LOADIT
               GIVING F3
           STOP RUN.
       LOADIT SECTION.
       L1.
           SORT SW2 ASCENDING KEY SK2 USING F1 GIVING F2.
*>--- test
*> id: pb1139_table_sort_legal_regions
*> rules: [SR-14.9.40.3-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1139 - THE FORMAT-2 TABLE SORT IS NOT SUBJECT TO SORT SR3.
      *>   cite.py --check 14.9.40.3 "A SORT statement shall not appear in imperative-statement-1 of an
      *>     exception-checking PERFORM statement, in an input or output procedure, or in a declarative
      *>     procedure." -> OK §2023:14.9.40.3 SR3
      *> §2023:14.9.40.3 prints SR3 under its FORMAT 1 sub-heading (SR3-SR12 are Format 1, SR13-SR15 Format 2), so the
      *> three bans bind the FILE-format SORT only, and nothing else restricts where a table SORT may be written.
      *> The statement used to draw COBOL1617 inside an exception-checking PERFORM, whatever its format.
      *> WHY EACH LEG CAN FAIL (expected values derived from the rules):
      *>   A  a table SORT in imperative-statement-1 of an exception-checking PERFORM sorts 312 to 123
      *>   B  a table SORT in the INPUT PROCEDURE of a file SORT sorts 321 DESCENDING to 321 and the file sort
      *>      then releases b2 and a1
      *>   C  a table SORT in the OUTPUT PROCEDURE sorts 132 ASCENDING to 123, and the file sort returns a1 then b2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139TL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1139tl.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC X(2).
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE PIC 9 OCCURS 3.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN.
           MOVE "312" TO TBL
           PERFORM
               SORT TE ASCENDING
           WHEN EC-ALL
               DISPLAY "EXC"
           END-PERFORM
           DISPLAY "A " TBL
           SORT SW ASCENDING KEY SR
               INPUT PROCEDURE IS LOADIT
               OUTPUT PROCEDURE IS SHOWIT
           GOBACK.
       LOADIT SECTION.
       L1.
           MOVE "321" TO TBL
           SORT TE DESCENDING
           DISPLAY "B " TBL
           MOVE "b2" TO SR
           RELEASE SR
           MOVE "a1" TO SR
           RELEASE SR.
       SHOWIT SECTION.
       S1.
           MOVE "132" TO TBL
           SORT TE ASCENDING
           DISPLAY "C " TBL
           RETURN SW AT END MOVE "Y" TO EOF-FLAG END-RETURN
           PERFORM UNTIL EOF-FLAG = "Y"
               DISPLAY SR
               RETURN SW AT END MOVE "Y" TO EOF-FLAG END-RETURN
           END-PERFORM.
END PROGRAM PB1139TL.
*>--- test
*> id: pb995-sort-record-size-using-giving
*> rules: [SR-14.9.40.3-5, SR-14.9.40.3-11]
*> portable: unverified
*>---
      *> kb/Work PB995 - THE RECORD SIZES OF A SORT-MERGE FILE AND THE FILES OF ITS USING AND GIVING PHRASES.
      *>   cite.py --check 14.9.40.3 "If the USING phrase is specified and the file description entry for file-name-1
      *>     describes variable-length records, the file description entry for file-name-2 shall describe neither
      *>     records smaller than the smallest record nor larger than the largest record described for file-name-1.
      *>     If the file description entry for file-name-1 describes fixed-length records, the file description entry
      *>     for file-name-2 shall not describe a record that is larger than the record described for file-name-1."
      *>     -> OK §2023:14.9.40.3 SR5
      *>   cite.py --check 14.9.40.3 "If the GIVING phrase is specified and the file description entry for
      *>     file-name-3 describes variable-length records, the file description entry for file-name-1 shall describe
      *>     neither records smaller than the smallest record nor larger than the largest record described for
      *>     file-name-3. If the file description entry for file-name-3 describes fixed-length records, the file
      *>     description entry for file-name-1 shall not describe a record that is larger than the record described
      *>     for file-name-3." -> OK §2023:14.9.40.3 SR11
      *> Each statement below breaks one arm and is refused (COBOL1757), the legal twin of each in
      *> 85/pb995_sort_merge_record_size_ranges:
      *>   1  SD fixed 5, USING a fixed 8-byte file                    SR5, fixed arm (the USING record is larger)
      *>   2  SD VARYING 3 TO 5, USING a fixed 2-byte file            SR5, variable arm, smaller than the smallest
      *>   3  SD VARYING 3 TO 5, USING a fixed 9-byte file            SR5, variable arm, larger than the largest
      *>   4  SD fixed 5, GIVING a variable file of 1 TO 2             SR11, variable arm, the SD's record is larger
      *>   5  SD fixed 5, GIVING a fixed 3-byte file                   SR11, fixed arm
      *>   6  SD VARYING 2 TO 6, GIVING a variable file of 3 TO 8      SR11, variable arm, the SD's smallest is smaller
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB995NG1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SDF ASSIGN TO "pb995f.tmp".
           SELECT SDV ASSIGN TO "pb995v.tmp".
           SELECT SDW ASSIGN TO "pb995w.tmp".
           SELECT INBIG ASSIGN TO "pb995big.dat".
           SELECT INSML ASSIGN TO "pb995sml.dat".
           SELECT INHUG ASSIGN TO "pb995hug.dat".
           SELECT OUV12 ASSIGN TO "pb995ov12.dat".
           SELECT OUF3 ASSIGN TO "pb995of3.dat".
           SELECT OUV38 ASSIGN TO "pb995ov38.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SDF.
       01 SF-REC PIC X(5).
       SD SDV
           RECORD IS VARYING IN SIZE FROM 3 TO 5 CHARACTERS.
       01 SV-REC.
          05 SV-K PIC XX.
          05 SV-X PIC X(3).
       SD SDW
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
       01 SW-REC.
          05 SW-K PIC XX.
          05 SW-X PIC X(4).
       FD INBIG.
       01 IB-REC PIC X(8).
       FD INSML.
       01 IS-REC PIC X(2).
       FD INHUG.
       01 IH-REC PIC X(9).
       FD OUV12
           RECORD IS VARYING IN SIZE FROM 1 TO 2 CHARACTERS.
       01 OV12-REC PIC X(2).
       FD OUF3.
       01 OF3-REC PIC X(3).
       FD OUV38
           RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS.
       01 OV38-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           SORT SDF ASCENDING KEY SF-REC USING INBIG GIVING OUF3
           SORT SDV ASCENDING KEY SV-K USING INSML GIVING OUV12
           SORT SDV ASCENDING KEY SV-K USING INHUG GIVING OUV38
           SORT SDF ASCENDING KEY SF-REC USING INSML GIVING OUV12
           SORT SDF ASCENDING KEY SF-REC USING INSML GIVING OUF3
           SORT SDW ASCENDING KEY SW-K USING INSML GIVING OUV38
           STOP RUN.
*>--- test
*> id: message-tag-refused-sort-file-key
*> rules: [SR-14.9.40.3-6]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-3 - a FILE SORT KEY OF CLASS MESSAGE-TAG IS REFUSED BY SR6 c).
      *>   cite.py --check 14.9.40.3 "Key data items shall not be of the class boolean, message-tag, object, or
      *>     pointer." -> OK §2023:14.9.40.3 SR6c
      *> SMT is a level-1 USAGE MESSAGE-TAG record of the SD (the placement 13.18.60.3 SR14 permits). The pointer twin is
      *> pb1173-sort-file-key-pointer; before the fix the message-tag key compiled with COBOL1756 and aborted the run.
      *> The SD record is one message tag, which has the 8-byte slot width (DataItem.PointerByteWidth), so the USING
      *> and GIVING records are X(8) and the key rule is the ONE reason the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTSORTFK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "mtsortfk.tmp".
           SELECT IN1 ASSIGN TO "mtsortfki.dat".
           SELECT OU1 ASSIGN TO "mtsortfko.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SMT USAGE MESSAGE-TAG.
       FD IN1.
       01 IR PIC X(8).
       FD OU1.
       01 OR1 PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY SMT USING IN1 GIVING OU1
           STOP RUN.
*>--- test
*> id: pb1173-sort-file-key-occurs
*> rules: [SR-14.9.40.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1173 — A FILE SORT KEY UNDER OCCURS IS REFUSED BY SR6 b) AND f), NOT BY THE SUBSCRIPT RULE.
      *>   cite.py --check 14.9.40.3 "Key data names shall not be subject to any OCCURS clauses" -> OK §2023:14.9.40.3 SR6b
      *>   cite.py --check 14.9.40.3 "None of the data items identified by key data-names may be described by an
      *>     entry that either contains an OCCURS clause or is subordinate to an entry that contains an OCCURS
      *>     clause." -> OK §2023:14.9.40.3 SR6f
      *> KOCC is a table; writing it unsubscripted used to draw COBOL2270 ("a table element needs a subscript"),
      *> true and beside the point: no subscript would make it a legal key. The key-admissibility predicate names the
      *> rule the statement breaks, for the key whether or not it is subscripted.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173FC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173fc.tmp".
           SELECT IN1 ASSIGN TO "pb1173fci.dat".
           SELECT OU1 ASSIGN TO "pb1173fco.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
          05 KOCC PIC X OCCURS 2.
       FD IN1.
       01 IR PIC X(3).
       FD OU1.
       01 OR1 PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY KOCC USING IN1 GIVING OU1
           STOP RUN.
*>--- test
*> id: pb1173-sort-file-key-pointer
*> rules: [SR-14.9.40.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1173 — A FILE SORT KEY OF CLASS POINTER IS THE SOURCE'S ERROR, NOT THE COMPILER'S GAP.
      *>   cite.py --check 14.9.40.3 "Key data items shall not be of the class boolean, message-tag, object, or
      *>     pointer." -> OK §2023:14.9.40.3 SR6c
      *> SPR is a level-1 USAGE POINTER record (the only place a pointer may be declared in an SD, §2023:13.18.60.3 SR14).
      *> A record with a pointer leaf has no image the sort store can hold, which the binder used to answer first
      *> (a COBOL1756 deferral that aborted the run unit) — hiding that the KEY is illegal at every edition.
      *> The key rules are asked of the key phrase before the record's image is.
      *> kb/Work PB2512 - the USING and GIVING records are sized to the SD record (its largest record, or its
      *> variable-length range), so the program breaks no rule of the record-size family (SORT SR5, SR11; MERGE
      *> SR3, SR12) and the key rule is the ONE reason it is refused.
      *> The SD record is one USAGE POINTER, which this implementation gives 8 bytes (DataItem.PointerByteWidth; the size
      *> is the implementor's, 13.18.60.4 GR23), so the USING and GIVING records are X(8).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173FP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173fp.tmp".
           SELECT IN1 ASSIGN TO "pb1173fpi.dat".
           SELECT OU1 ASSIGN TO "pb1173fpo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SPR USAGE POINTER.
       FD IN1.
       01 IR PIC X(8).
       FD OU1.
       01 OR1 PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY SPR USING IN1 GIVING OU1
           STOP RUN.
*>--- test
*> id: pb1173-sort-file-key-variable-group
*> rules: [SR-14.9.40.3-6]
*> portable: unverified
*>---
      *> kb/Work PB2512 - A FILE SORT KEY THAT IS A VARIABLE-LENGTH GROUP IS REFUSED BY SR6 d).
      *>   cite.py --check 14.9.40.3 "A key data item shall not be a variable-length group, an occurs-depending-on
      *>     data item, a dynamic-length elementary item or an item subordinate to a dynamic-capacity table."
      *>     -> OK 14.9.40.3 6) d)
      *>   cite.py --check 8.5.1.12.1 "A variable-length group is a group item whose data description has at least one
      *>     dynamic-length elementary item or dynamic-capacity table as a subordinate item." -> OK 8.5.1.12.1
      *> The Format 2 twin is pb1173-sort-table-key-variable-group. KVG holds a dynamic-length elementary item.
      *> The USING and GIVING records are sized to the SD record (K1 + KVG is 1 to 4 bytes), so the record-size rules (SORT SR5, SR11) hold
      *> and the key rule is the ONE reason the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2512SV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb2512sv.tmp".
           SELECT IN1 ASSIGN TO "pb2512svi.dat".
           SELECT OU1 ASSIGN TO "pb2512svo.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 K1 PIC X.
          05 KVG.
             10 KD PIC X DYNAMIC LENGTH LIMIT 3.
       FD IN1.
       01 IR PIC X(4).
       FD OU1.
       01 OR1 PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY KVG USING IN1 GIVING OU1
           STOP RUN.
*>--- test
*> id: pb994-sort-giving-indexed-descending-first-key
*> rules: [SR-14.9.40.3-9]
*> portable: unverified
*>---
      *> kb/Work PB994 - SORT GIVING AN INDEXED FILE WITH A DESCENDING FIRST KEY IS REFUSED BY SR9.
      *>   cite.py --check 14.9.40.3 "If file-name-3 references an indexed file, the first specification of data-name-1
      *>     shall be associated with an ASCENDING phrase and the data item referenced by that data-name-1 shall begin
      *>     at the same byte location within its record and occupy the same number of bytes as the prime record key
      *>     for that file." -> OK §2023:14.9.40.3 SR9
      *> The records would reach F1 in DESCENDING order, not the ascending prime-key order an indexed file is built in.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB994A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB994A.tmp".
           SELECT F1 ASSIGN TO "PB994A1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB994A2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT R1 ASSIGN TO "PB994A3.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC XX.
          05 SV PIC XX.
       FD F1.
       01 FR1.
          05 IK PIC XX.
          05 IV PIC XX.
       FD F2.
       01 FR2.
          05 IK2 PIC XX.
          05 IV2 PIC XX.
       FD R1.
       01 RR1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 99.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW DESCENDING KEY SK USING R1 GIVING F1
           STOP RUN.
*>--- test
*> id: pb994-sort-giving-indexed-key-not-prime-bytes
*> rules: [SR-14.9.40.3-9]
*> portable: unverified
*>---
      *> kb/Work PB994 - SORT GIVING AN INDEXED FILE WHOSE FIRST KEY IS NOT THE PRIME KEY'S BYTES IS REFUSED BY SR9.
      *>   cite.py --check 14.9.40.3 "If file-name-3 references an indexed file, the first specification of data-name-1
      *>     shall be associated with an ASCENDING phrase and the data item referenced by that data-name-1 shall begin
      *>     at the same byte location within its record and occupy the same number of bytes as the prime record key
      *>     for that file." -> OK §2023:14.9.40.3 SR9
      *> The first key SV lies at bytes 3-4 of the SD record; the prime record key IK of F1 is bytes 1-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB994B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB994B.tmp".
           SELECT F1 ASSIGN TO "PB994B1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB994B2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT R1 ASSIGN TO "PB994B3.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC XX.
          05 SV PIC XX.
       FD F1.
       01 FR1.
          05 IK PIC XX.
          05 IV PIC XX.
       FD F2.
       01 FR2.
          05 IK2 PIC XX.
          05 IV2 PIC XX.
       FD R1.
       01 RR1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 99.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SW ASCENDING KEY SV USING R1 GIVING F1
           STOP RUN.
