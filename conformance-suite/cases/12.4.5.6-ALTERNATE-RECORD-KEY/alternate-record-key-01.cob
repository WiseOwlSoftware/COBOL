      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb756_alternate_record_key_spellings
      *> rules: [FMT-12.4.5.6.2]
      *> accept: [85]
      *>---
      *> kb/Work PB756 - the ALTERNATE RECORD KEY clause's printed spellings, which the tightening of
      *> `RECORD?` to `RECORD` must keep. ISO 12.4.5.6.2 prints `ALTERNATE RECORD KEY IS data-name-1 ...`
      *> with ALTERNATE and RECORD underlined and KEY and IS plain (printed page 350 / folio 320: RECORD's
      *> box 131.86-171.34 carries a rule at 133.25-170.36, 94.0% cover; KEY's and IS's boxes carry none).
      *>   cite.py --check 8.3.2.4.3 "uppercase words that are not underlined are called optional words"
      *>     -> OK 8.3.2.4.3
      *> So `ALTERNATE RECORD KEY IS AK1`, `ALTERNATE RECORD AK2` and `ALTERNATE RECORD KEY AK3` are all
      *> conforming, at every edition (the clause and its words are unchanged since 1985); `ALTERNATE KEY
      *> IS k` is negative/pb756-alternate-record-omitted.
      *>
      *> EXPECTED VALUES, DERIVED: 12.4.5.6.4 GR1 - "An ALTERNATE RECORD KEY clause specifies an alternate
      *> record key for the file with which this clause is associated." Each of the three clauses declares
      *> a key, so a random READ naming it as the key of reference (the 14.9.30.2 KEY phrase)
      *> retrieves the record whose key equals the value moved into it: record 01 carries AK1=AAAA,
      *> AK2=BBBB, AK3=CCCC and record 02 carries AK1=DDDD, AK2=EEEE, AK3=FFFF, so reading by AK1=DDDD,
      *> AK2=BBBB and AK3=FFFF returns primary keys 02, 01 and 02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB756ALTSP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb756-alt-spellings.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-AK1
               ALTERNATE RECORD R-AK2
               ALTERNATE RECORD KEY R-AK3 WITH DUPLICATES
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-AK1 PIC X(4).
          05 R-AK2 PIC X(4).
          05 R-AK3 PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "01AAAABBBBCCCC" TO R.
           WRITE R INVALID KEY CONTINUE END-WRITE
           .
           DISPLAY "W1=" WS-FS.
           MOVE "02DDDDEEEEFFFF" TO R.
           WRITE R INVALID KEY CONTINUE END-WRITE
           .
           DISPLAY "W2=" WS-FS.
           CLOSE F.
           OPEN INPUT F.
           MOVE "DDDD" TO R-AK1.
           READ F KEY IS R-AK1
               INVALID KEY DISPLAY "AK1 MISSING"
               NOT INVALID KEY DISPLAY "AK1->" R-KEY
           END-READ.
           MOVE "BBBB" TO R-AK2.
           READ F KEY IS R-AK2
               INVALID KEY DISPLAY "AK2 MISSING"
               NOT INVALID KEY DISPLAY "AK2->" R-KEY
           END-READ.
           MOVE "FFFF" TO R-AK3.
           READ F KEY IS R-AK3
               INVALID KEY DISPLAY "AK3 MISSING"
               NOT INVALID KEY DISPLAY "AK3->" R-KEY
           END-READ.
           CLOSE F.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM PB756ALTSP.
      *>--- test
      *> id: l1_read_key_of_reference
      *> rules: [GR-12.4.5.6.4-1, GR-14.9.30.4-30, GR-14.9.30.4-31]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.30.4 GR30 and GR31 — which key becomes the key of
      *> reference on a Format-2 (random) READ of an indexed file, and
      *> how long it lasts.
      *> GR30 "if the KEY phrase is specified, data-name-1 or
      *>   record-key-name-1 is established as the key of reference for
      *>   this retrieval.  If the dynamic access mode is specified,
      *>   this key of reference is also used for retrievals by any
      *>   subsequent executions of sequential format READ statements
      *>   ... until a different key of reference is established."
      *> GR31 is the same sentence for an ABSENT KEY phrase, with "the
      *>   prime record key" established instead.
      *> The key of reference is not directly displayable, so it is
      *> measured by the record the FOLLOWING sequential READ selects
      *> (§2023:14.9.30.4 GR21 rule e reads it through the file position
      *> indicator).  The file is built so the two orders are exact
      *> opposites — prime 01 02 03 04 against alternate AA(04) BB(03)
      *> CC(02) DD(01) — and each leg's second line is the answer only
      *> one of them can give.
      *>
      *> LEG A (GR30, KEY IS written).  A1 fetches 02 by its ALTERNATE
      *> key "CC".  A2 is the sequential read that follows: in
      *> alternate-key order the record after CC is DD, i.e. 01.  A
      *> prime key of reference would have given 03.  A3 confirms DD is
      *> the last record under that key of reference (at end '10').
      *> LEG B (GR31, no KEY phrase).  B1 re-establishes the ALTERNATE
      *> as the key of reference, so B2's bare random READ is the one
      *> under test: GR31 makes the PRIME key the key of reference for
      *> that retrieval and for the reads after it.  B3 must therefore
      *> walk in PRIME order and give 02.  Had B2 left the alternate
      *> standing, B3 would be the at end '10' (nothing follows DD).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RD30A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1rd30a.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-ALT
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-ALT PIC X(2).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "01" TO R-KEY.
           MOVE "DD" TO R-ALT.
           WRITE R.
           MOVE "02" TO R-KEY.
           MOVE "CC" TO R-ALT.
           WRITE R.
           MOVE "03" TO R-KEY.
           MOVE "BB" TO R-ALT.
           WRITE R.
           MOVE "04" TO R-KEY.
           MOVE "AA" TO R-ALT.
           WRITE R.
           CLOSE F.
      *> LEG A - GR30: the KEY phrase names the alternate key.
           OPEN INPUT F.
           MOVE "CC" TO R-ALT.
           READ F KEY IS R-ALT
               INVALID KEY DISPLAY "A1-INV"
           END-READ.
           DISPLAY "A1=" F-ST " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "A2-ATEND" END-READ.
           DISPLAY "A2=" F-ST " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "A3-ATEND=" F-ST END-READ.
           CLOSE F.
      *> LEG B - GR31: no KEY phrase, so the prime record key.
           OPEN INPUT F.
           MOVE "CC" TO R-ALT.
           READ F KEY IS R-ALT
               INVALID KEY DISPLAY "B1-INV"
           END-READ.
           DISPLAY "B1=" F-ST " " R-KEY "/" R-ALT.
           MOVE "01" TO R-KEY.
           READ F INVALID KEY DISPLAY "B2-INV" END-READ.
           DISPLAY "B2=" F-ST " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "B3-ATEND" END-READ.
           DISPLAY "B3=" F-ST " " R-KEY "/" R-ALT.
           CLOSE F.
           GOBACK.
       END PROGRAM L1RD30A.
      *>--- test
      *> id: l1c01_alt_key_duplicates
      *> rules: [GR-12.4.5.6.4-4]
      *> accept: [85]
      *>---
      *> ISO §2023:12.4.5.6.4 GR4 — alternate key without/with DUPLICATES
      *> THE RULE: "If the DUPLICATES phrase is not specified, the value
      *> of the associated alternate record key shall not be equal to
      *> the value of the same alternate record key in another record in
      *> the physical file."
      *>   cite.py --check 12.4.5.6.4 "If the DUPLICATES phrase is not
      *>     specified, the value of the associated alternate record key
      *>     shall not be equal to the value of the same alternate
      *>     record key in another record in the physical file"
      *>     -> OK §2023:12.4.5.6.4 GR4
      *> ITS OBSERVABLE CONSEQUENCES:
      *>   cite.py --check 14.9.51.4 "When an alternate record key of
      *>     the record to be written does not allow duplicates and the
      *>     value of that alternate record key is equal to the value of
      *>     the corresponding alternate record key of a record in the
      *>     file, the I-O status associated with the write file
      *>     connector is set to '22'" -> OK §2023:14.9.51.4 GR42
      *>   cite.py --check 14.9.35.4 "When an alternate record key of
      *>     the record to be replaced does not allow duplicates and the
      *>     value of that alternate record key is equal to the value of
      *>     the corresponding alternate record key of a record in that
      *>     physical file, the I-O status associated with the rewrite
      *>     file connector is set to '22'" -> OK §2023:14.9.35.4 GR25
      *>   cite.py --check 9.1.13.2 "For a REWRITE or WRITE statement,
      *>     the record just written created a duplicate key value for
      *>     at least one alternate record key for which duplicates are
      *>     allowed" -> OK §2023:9.1.13.2 GR2   (I-O status '02')
      *> AK1 is unique (no DUPLICATES); AK2 is WITH DUPLICATES.
      *> DERIVATION of every .out line:
      *>   W1 0001/AAAA/XX  nothing to equal              -> W1 00
      *>   W2 0002/AAAA/YY  AK1 = W1's AK1, no DUPLICATES
      *>                                         -> W2 IK, W2 22
      *>   W3 0003/BBBB/XX  AK2 = W1's AK2, DUPLICATES    -> W3 02
      *>   W4 0004/AAAB/ZZ  AK1 differs from AAAA         -> W4 00
      *>   RW 0004 with AK1 := BBBB, = W3's AK1  -> RW IK, RW 22
      *>   read by prime key: 0001, 0003, 0004 (W2 was never stored,
      *>   and the failed REWRITE left 0004's AK1 as AAAB)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "L1C01C.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS AK1
               ALTERNATE RECORD KEY IS AK2 WITH DUPLICATES
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC.
          05 PK  PIC X(4).
          05 AK1 PIC X(4).
          05 AK2 PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS  PIC XX.
       01 EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "0001AAAAXX" TO REC
           WRITE REC INVALID KEY DISPLAY "W1 IK" END-WRITE
           DISPLAY "W1 " FS
           MOVE "0002AAAAYY" TO REC
           WRITE REC INVALID KEY DISPLAY "W2 IK" END-WRITE
           DISPLAY "W2 " FS
           MOVE "0003BBBBXX" TO REC
           WRITE REC INVALID KEY DISPLAY "W3 IK" END-WRITE
           DISPLAY "W3 " FS
           MOVE "0004AAABZZ" TO REC
           WRITE REC INVALID KEY DISPLAY "W4 IK" END-WRITE
           DISPLAY "W4 " FS
           CLOSE F
           OPEN I-O F
           MOVE "0004" TO PK
           READ F INVALID KEY DISPLAY "R4 IK" END-READ
           MOVE "BBBB" TO AK1
           REWRITE REC INVALID KEY DISPLAY "RW IK" END-REWRITE
           DISPLAY "RW " FS
           MOVE LOW-VALUES TO PK
           START F KEY IS NOT LESS THAN PK
               INVALID KEY DISPLAY "ST IK"
           END-START
           PERFORM UNTIL EOF = "Y"
               READ F NEXT RECORD
                   AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY "REC " REC
               END-READ
           END-PERFORM
           CLOSE F
           EXIT PROGRAM.
       END PROGRAM L1C01C.
      *>--- test
      *> id: l1c01_alt_key_equality_collating
      *> rules: [GR-12.4.5.6.4-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:12.4.5.6.4 GR4 — alternate key equality under the key's
      *> collating sequence
      *> THE RULE: "The equality or inequality is based on the collating
      *> sequence used for the file according to the rules for a
      *> relation condition."
      *>   cite.py --check 12.4.5.6.4 "The equality or inequality is
      *>     based on the collating sequence used for the file according
      *>     to the rules for a relation condition" -> OK §2023:12.4.5.6.4 GR4
      *>   cite.py --check 12.4.5.6.4 "If the DUPLICATES phrase is not
      *>     specified, the value of the associated alternate record key
      *>     shall not be equal to the value of the same alternate
      *>     record key in another record in the physical file"
      *>     -> OK §2023:12.4.5.6.4 GR4
      *>   cite.py --check 12.4.5.7.4 "Alphabet-name-3 applies to record
      *>     keys identified by data-name-1 or record-key-name-1"
      *>     -> OK §2023:12.4.5.7.4 GR6
      *>   cite.py --check 12.3.7.4 "ALSO" -> OK §2023:12.3.7.4 GR7
      *>     (item k) 6: ALSO puts literal-1 and literal-3 "to the
      *>     same ordinal position in the collating sequence")
      *>   cite.py --check 14.9.51.4 "When an alternate record key of
      *>     the record to be written does not allow duplicates and the
      *>     value of that alternate record key is equal to the value of
      *>     the corresponding alternate record key of a record in the
      *>     file, the I-O status associated with the write file
      *>     connector is set to '22'" -> OK §2023:14.9.51.4 GR42
      *> 2002 dir: the key-level COLLATING SEQUENCE OF clause is 2002.
      *> FOLD puts "A"/"a" at one position and "B"/"b" at one position.
      *> AK1 collates by FOLD, AK2 (no clause) by the native sequence;
      *> neither key allows duplicates.
      *> DERIVATION of every .out line:
      *>   W1 0001 AK1=Ab AK2=Ab                        -> W1 00
      *>   W2 0002 AK1=aB: under FOLD aB = Ab           -> W2 IK, W2 22
      *>   W3 0003 AK1=Ac: "c" is unlisted, after every
      *>      listed char, so Ac <> Ab; AK2=aB <> Ab in
      *>      the native sequence                        -> W3 00
      *>   W4 0004 AK1=Qz; AK2=AB <> Ab, <> aB natively  -> W4 00
      *>   read by prime key: 0001, 0003, 0004
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET FOLD IS "A" ALSO "a" "B" ALSO "b".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "L1C01D.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS AK1
               ALTERNATE RECORD KEY IS AK2
               FILE STATUS IS FS
               COLLATING SEQUENCE OF AK1 IS FOLD.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC.
          05 PK  PIC X(4).
          05 AK1 PIC X(2).
          05 AK2 PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS  PIC XX.
       01 EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "0001AbAb" TO REC
           WRITE REC INVALID KEY DISPLAY "W1 IK" END-WRITE
           DISPLAY "W1 " FS
           MOVE "0002aBQ1" TO REC
           WRITE REC INVALID KEY DISPLAY "W2 IK" END-WRITE
           DISPLAY "W2 " FS
           MOVE "0003AcaB" TO REC
           WRITE REC INVALID KEY DISPLAY "W3 IK" END-WRITE
           DISPLAY "W3 " FS
           MOVE "0004QzAB" TO REC
           WRITE REC INVALID KEY DISPLAY "W4 IK" END-WRITE
           DISPLAY "W4 " FS
           CLOSE F
           OPEN INPUT F
           PERFORM UNTIL EOF = "Y"
               READ F NEXT RECORD
                   AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY "REC " REC
               END-READ
           END-PERFORM
           CLOSE F
           GOBACK.
       END PROGRAM L1C01D.
      *>--- test
      *> id: pb1025-alternate-key-beyond-minimum
      *> rules: [SR-12.4.5.6.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB1025 - ISO 12.4.5.6.3 SR5: "If the indexed file
      *> contains variable-length records, each data-name-1 and
      *> data-name-2 shall be contained within the first x bytes of the
      *> record, where x equals the minimum record size specified for
      *> the file." The minimum here is 10 and the ALTERNATE KEY occupies
      *> bytes 11-12, so the entry is rejected. The rule was unenforced:
      *> the key was sliced from past the end of a 10-byte record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1025NEG3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1025neg3.idx"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FH
               ALTERNATE RECORD KEY IS FK.
       DATA DIVISION.
       FILE SECTION.
       FD F
           RECORD IS VARYING IN SIZE FROM 10 TO 50 CHARACTERS.
       01 FR.
          05 FH PIC X(10).
          05 FK PIC X(2).
          05 FT PIC X(38).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
