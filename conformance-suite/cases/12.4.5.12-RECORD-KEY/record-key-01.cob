      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb354_start_generic_key_ok
      *> rules: [GR-12.4.5.12.4-4, SR-14.9.41.3-6, FMT-12.4.5.12.2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 §2023:14.9.41.3 SR6 — the COMPLEMENT of the screen
      *> kb/Work PB354 tightened. SR6 admits data-name-1 that is
      *>   a) "A data item specified as a prime or alternate record key
      *>      associated with file-name-1", or
      *>   b) a data item whose "leftmost character position within a
      *>      record of the file corresponds to the leftmost character
      *>      position of a prime or alternate record key" (b 1.), that
      *>      "has the same class, category, and usage as that record
      *>      key" (b 2.) and whose "length is not greater than the
      *>      length of that record key" (b 3.).
      *> A screen is evidence about what it RETURNED, never about what
      *> it dropped, so every accepting shape is walked here:
      *>   K1  the declared prime key itself                  (SR6 a)
      *>   K2  an item at the prime key's identical BYTE
      *>       POSITIONS in a SECOND record description —
      *>       §2023:12.4.5.12.4 GR4 makes those positions
      *>       "implicitly referenced as keys for all other
      *>       record description entries"                    (SR6 a)
      *>   K3  a SHORTER same-class/category/usage item at the
      *>       prime key's leftmost position: a generic key,
      *>       which compares on its own length              (SR6 b)
      *>   K4  the declared alternate key itself              (SR6 a)
      *>   K5  a shorter generic key over the ALTERNATE key   (SR6 b)
      *> The three records are keyed AAAAAA / AABBBB / BBBBBB with
      *> alternate keys AA01 / AA02 / BB01, so a 3-character generic
      *> prime key "AAB" selects the SECOND record (not the first,
      *> which "AAA" would) and a 2-character generic alternate "BB"
      *> selects the third — each answer is unreachable by accident.
      *> §2023:14.9.30.4 GR21 (sequential arm b) makes the START-selected
      *> record the one the following READ NEXT delivers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P354GENK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "p354genk.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY   PIC X(6).
          05 IX-ALT   PIC X(4).
          05 IX-DATA  PIC X(6).
       01 IX-VIEW.
          05 VW-KEY   PIC X(6).
          05 VW-ALT   PIC X(4).
          05 VW-TAIL  PIC X(6).
       01 IX-GEN.
          05 GN-PFX   PIC X(3).
          05 GN-FILL  PIC X(3).
          05 GN-APFX  PIC X(2).
          05 GN-REST  PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           MOVE "AAAAAA" TO IX-KEY
           MOVE "AA01"   TO IX-ALT
           MOVE "REC-01" TO IX-DATA
           WRITE IX-REC
           MOVE "AABBBB" TO IX-KEY
           MOVE "AA02"   TO IX-ALT
           MOVE "REC-02" TO IX-DATA
           WRITE IX-REC
           MOVE "BBBBBB" TO IX-KEY
           MOVE "BB01"   TO IX-ALT
           MOVE "REC-03" TO IX-DATA
           WRITE IX-REC
           CLOSE IXF
           OPEN INPUT IXF
      *> K1 — the declared prime key (SR6 a).
           MOVE "AABBBB" TO IX-KEY
           START IXF KEY IS = IX-KEY
               INVALID KEY DISPLAY "K1-INV"
               NOT INVALID KEY DISPLAY "K1-OK"
           END-START
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "K1=" IX-DATA
      *> K2 — the same byte positions in a second record description
      *> (§2023:12.4.5.12.4 GR4 makes them the prime key implicitly).
           MOVE "BBBBBB" TO VW-KEY
           START IXF KEY IS = VW-KEY
               INVALID KEY DISPLAY "K2-INV"
               NOT INVALID KEY DISPLAY "K2-OK"
           END-START
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "K2=" IX-DATA
      *> K3 — a 3-character generic prime key (SR6 b).
           MOVE "AAB" TO GN-PFX
           START IXF KEY IS = GN-PFX
               INVALID KEY DISPLAY "K3-INV"
               NOT INVALID KEY DISPLAY "K3-OK"
           END-START
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "K3=" IX-DATA
      *> K4 — the declared alternate key (SR6 a).
           MOVE "AA02" TO IX-ALT
           START IXF KEY IS = IX-ALT
               INVALID KEY DISPLAY "K4-INV"
               NOT INVALID KEY DISPLAY "K4-OK"
           END-START
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "K4=" IX-DATA
      *> K5 — a 2-character generic ALTERNATE key (SR6 b).
           MOVE "BB" TO GN-APFX
           START IXF KEY IS = GN-APFX
               INVALID KEY DISPLAY "K5-INV"
               NOT INVALID KEY DISPLAY "K5-OK"
           END-START
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "K5=" IX-DATA
           CLOSE IXF
           GOBACK.
       END PROGRAM P354GENK.
      *>--- test
      *> id: pb850_edited_subordinate_key_group
      *> rules: [SR-12.4.5.12.3-2]
      *> accept: [85]
      *>---
      *> ISO 1989:2023 12.4.5.12.3 SR2 names "a data item of category
      *> alphanumeric or category national" for the RECORD KEY. An edited
      *> elementary key is neither (8.5.2.1 Table 2 lists alphanumeric-edited
      *> as a category of its own; the negative golden
      *> pb850-record-key-alphanumeric-edited). A GROUP key holding an edited
      *> subordinate is still legal: 13.18.29.4 GR3 makes a group with no
      *> GROUP-USAGE clause an alphanumeric group item, and 8.5.2.3 3) makes
      *> that category alphanumeric whatever its subordinates are. This golden
      *> pins that the tightened screen (kb/Work PB850) still admits it and the
      *> key works: records written out of key order come back in key order,
      *> and a random READ finds a record by the edited image of its key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB850GK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb850gk.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS IX-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY.
             10 IX-KEY-ED PIC XXBXX.
             10 IX-KEY-NO PIC 9(3).
          05 IX-DATA PIC X(8).
       WORKING-STORAGE SECTION.
       01 IX-STATUS PIC XX.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           MOVE "CDEF" TO IX-KEY-ED
           MOVE 2 TO IX-KEY-NO
           MOVE "SECOND" TO IX-DATA
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           MOVE "ABCD" TO IX-KEY-ED
           MOVE 1 TO IX-KEY-NO
           MOVE "FIRST" TO IX-DATA
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           CLOSE IXF
           DISPLAY "WRITE " IX-STATUS
           OPEN INPUT IXF
           PERFORM UNTIL EOF-FLAG = "Y"
               READ IXF NEXT RECORD
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY "[" IX-KEY "] " IX-DATA
               END-READ
           END-PERFORM
           MOVE "CD EF002" TO IX-KEY
           READ IXF KEY IS IX-KEY
               INVALID KEY DISPLAY "NOT FOUND " IX-STATUS
               NOT INVALID KEY DISPLAY "FOUND " IX-DATA
           END-READ
           CLOSE IXF
           EXIT PROGRAM.
       END PROGRAM PB850GK.
      *>--- test
      *> id: pb5871-keys-status-alphabetic-refused
      *> rules: [SR-12.4.5.12.3-2, SR-12.4.5.6.3-2, SR-12.4.5.8.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5871 - §2023:12.4.5.12.3 SR2 (RECORD KEY) and
      *>   §2023:12.4.5.6.3 SR2 (ALTERNATE RECORD KEY) require a data
      *>   item "of category alphanumeric or category national" and
      *>   §2023:12.4.5.8.3 SR2 (FILE STATUS) a two-character data item
      *>   "of the category alphanumeric". RK, AK and FS are PIC A,
      *>   category alphabetic, a category of its own (§2023:8.5.2.1
      *>   Table 2), and from COBOL-2014 on no sentence treats an
      *>   alphabetic item as alphanumeric (§2014:E.2). Expected:
      *>   COBOL0863 (the keys) and COBOL2455 (the status item) at 2014
      *>   and 2023; the 2002 twin pb5871-keys-status-alphabetic-2002
      *>   accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5871L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5871l.dat"
              ORGANIZATION IS INDEXED
              ACCESS MODE IS DYNAMIC
              RECORD KEY IS RK
              ALTERNATE RECORD KEY IS AK
              FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC.
          05 RK PIC A(4).
          05 AK PIC A(3).
          05 DT PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC AA.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           CLOSE F
           STOP RUN.
      *>--- test
      *> id: pb1025-indexed-key-beyond-minimum
      *> rules: [SR-12.4.5.12.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB1025 - ISO 12.4.5.12.3 SR4: "If the indexed file
      *> contains variable-length records, data-name-1 and each
      *> data-name-2 shall be contained within the first n bytes of the
      *> record, where n equals the minimum record size specified for
      *> the file." The minimum here is 10 and the RECORD KEY occupies
      *> bytes 11-12, so the entry is rejected. The rule was unenforced:
      *> the key was sliced from past the end of a 10-byte record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1025NEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1025neg.idx"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK.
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
