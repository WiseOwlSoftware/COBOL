      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5883-read-key-subscripted
      *> rules: [SR-14.9.30.3-11, SR-14.9.30.3-12]
      *> portable: unverified
      *>---
      *> kb/Work PB5883. "Data-name-1 or record-key-name-1 may be qualified" (ISO 14.9.30.3 SR12), and a
      *> data-name in a general format is a qualified-data-name with no subscript (8.4.2.2.2 Format 1; at
      *> 2014 the same, 14.9.29.2 SR10). IX-T (1) lies at the prime key's positions in a second record of
      *> the file, but a subscripted table element is no data-name-1, so the READ is refused (COBOL2024)
      *> at 2014 and 2023. COBOL-2002 reads data-name-n "including qualification and subscription if
      *> needed" (2002 5.1.3, kb/Work PB5602), so it is not refused there. The leg fails if it compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5883T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb5883t.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(4).
          05 IX-DATA PIC X(5).
       01 IX-REC2.
          05 IX-T PIC X(4) OCCURS 2 TIMES.
          05 FILLER  PIC X(1).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT IXF.
           MOVE "BBBB" TO IX-T (1).
           READ IXF KEY IS IX-T (1)
               INVALID KEY DISPLAY "INV-1"
               NOT INVALID KEY DISPLAY "R1 " IX-DATA
           END-READ.
           CLOSE IXF.
           STOP RUN.
      *>--- test
      *> id: pb481-read-key-refmod
      *> rules: [SR-14.9.30.3-12, SR-8.4.3.3.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB481 - ISO 14.9.30.3 SR11: "Data-name-1 or record-key-name-1 shall be specified in the RECORD KEY
      *> clause or an ALTERNATE RECORD KEY clause associated with file-name-1." An identity over data items, and
      *> 8.4.3.3.4 GR5 makes IX-KEY(1:3) a different one: "Reference modification creates a unique data item that is
      *> a subset of the data item referenced by identifier-1." START's twin rule was fixed by kb/Work PB602; this
      *> READ arm still asked the base item and compiled clean, reading on the whole key.
      *> kb/Work PB5883: the reference-modifier is now refused first, by the one shape screen every KEY
      *> phrase asks (COBOL2024): "where data-name-n is used in a general format or syntax rule, then
      *> reference-modification is not permitted" (ISO 8.4.3.3.3 NOTE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB481N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb481n4.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(6).
          05 IX-DATA PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT IXF.
           READ IXF KEY IS IX-KEY(1:3)
               INVALID KEY DISPLAY "INVALID"
           END-READ.
           CLOSE IXF.
           STOP RUN.
      *>--- test
      *> id: pb3569-read-invalid-key-sequential-access
      *> rules: [SR-14.9.30.3-8, GR-14.9.30.4-19, FMT-14.9.30.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3569 (the review's sibling arm). ISO 14.9.30.3 SR8
      *> implies the NEXT phrase when neither NEXT nor PREVIOUS is
      *> specified and ACCESS MODE SEQUENTIAL is specified, and ISO
      *> 14.9.30.4 GR19 makes an implicit NEXT a sequential read (each
      *> citation through cite.py --check). ISO 14.9.30.2 prints the
      *> INVALID KEY bracket in Format 2 only, so the READ below, on an
      *> INDEXED file whose access mode is sequential (assumed: the clause
      *> is not written, 12.4.5.5.3 GR1), writes a phrase its Format-1 read
      *> has no place for. It is the same refusal, with the same seam and
      *> wording, that pb334-read-not-invalid-key-sequential-org draws on a
      *> SEQUENTIAL-organization file: COBOL1720, an error under strict.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3569D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB3569D.TMP"
               ORGANIZATION IS INDEXED
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05 IX-KEY     PIC X(3).
           05 IX-DATA    PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT IXF
           READ IXF
               INVALID KEY DISPLAY "INVALID"
           END-READ
           CLOSE IXF
           STOP RUN.
      *>--- test
      *> id: pb3569-read-key-sequential-access-written
      *> rules: [SR-14.9.30.3-8, GR-14.9.30.4-19, FMT-14.9.30.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3569. The same rule as pb3569-read-key-sequential-
      *> access-default, with ACCESS MODE IS SEQUENTIAL WRITTEN: ISO
      *> 14.9.30.3 SR8 implies the NEXT phrase when neither NEXT nor
      *> PREVIOUS is specified and ACCESS MODE SEQUENTIAL is specified,
      *> and ISO 14.9.30.4 GR19 makes an implicit NEXT a sequential read,
      *> which has no KEY phrase (each citation through cite.py --check).
      *> The refusal is COBOL0864 at every edition and names the access
      *> mode without the "not specified" clause the default spelling
      *> carries, and the implied NEXT, and no phrase: the statement
      *> writes none of NEXT, PREVIOUS, ADVANCING, AT END or NOT AT END.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3569B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB3569B.TMP"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05 IX-KEY     PIC X(3).
           05 IX-DATA    PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT IXF
           READ IXF KEY IS IX-KEY
               INVALID KEY DISPLAY "INVALID"
           END-READ
           CLOSE IXF
           STOP RUN.
      *>--- test
      *> id: pb3569-read-key-sequential-access-default
      *> rules: [SR-14.9.30.3-8, GR-14.9.30.4-19, GR-12.4.5.5.3-1, FMT-14.9.30.2]
      *> portable: unverified
      *>---
      *> kb/Work PB3569. ISO 14.9.30.3 SR8: "If neither the NEXT phrase nor
      *> the PREVIOUS phrase is specified and ACCESS MODE SEQUENTIAL is
      *> specified in the file control entry for file-name-1, the NEXT
      *> phrase is implied." ISO 14.9.30.4 GR19: "An implicit or explicit
      *> NEXT phrase or a PREVIOUS phrase results in a sequential read:
      *> otherwise, the read is a random read and the rules for format 2
      *> apply." ISO 12.4.5.5.3 GR1: "If the ACCESS MODE clause is not
      *> specified, sequential access is assumed." (each citation through
      *> cite.py --check). The file below has no ACCESS MODE clause, so its
      *> access mode is sequential (GR1), SR8 implies NEXT and GR19 makes
      *> the READ a sequential read, which has no KEY phrase (ISO 14.9.30.2
      *> prints it in Format 2, the random read, only). The statement
      *> writes none of NEXT, PREVIOUS, ADVANCING, AT END or NOT AT END, so
      *> the refusal (COBOL0864 at every edition: neither the KEY phrase
      *> nor ACCESS MODE carries an edition marker) names the file's access
      *> mode (assumed, because the clause is not written) and the IMPLIED
      *> NEXT, and no phrase the statement wrote. It is the same reading of
      *> SR8 and GR19 the compiler uses to refuse INVALID KEY on a
      *> sequential READ (COBOL1720). The legal twin is the same READ on a
      *> file whose ACCESS MODE is RANDOM or DYNAMIC
      *> (l1_read_key_of_reference).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3569A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB3569A.TMP"
               ORGANIZATION IS INDEXED
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05 IX-KEY     PIC X(3).
           05 IX-DATA    PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT IXF
           READ IXF KEY IS IX-KEY
               INVALID KEY DISPLAY "INVALID"
           END-READ
           CLOSE IXF
           STOP RUN.
      *>--- test
      *> id: pb5102_dynamic_at_end_implies_next
      *> rules: [SR-14.9.30.3-9]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> §2023:14.9.30.3 SR9: "If neither the NEXT phrase nor the PREVIOUS
      *> phrase is specified and ACCESS MODE DYNAMIC is specified in the
      *> file control entry for file-name-1, the NEXT phrase is implied if
      *> any of the following phrases is specified: ADVANCING, AT END, or
      *> NOT AT END." So READ IFILE RECORD AT END on a dynamic file is the
      *> sequential read: the later editions accept it where COBOL-85 refuses
      *> it (§1985:IX.4.5.3 SR5, COBOL7144, kb/Work PB5102 - the refusal is
      *> conformance-suite/wiseowl/diagnostics/1985-SR-IX_4_5_3-5.json).
      *> The random read of key 001 makes record ALPHA available and sets
      *> the position; the AT END read is then the NEXT read (GR19), so it
      *> makes BRAVO available, and the third finds no record: AT END.
      *> A compiler that bound the AT END read as a random read would
      *> re-read ALPHA's key from the record area and print ALPHA twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5102IMPLNEXT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "PB5102IF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05  IKEY  PIC X(3).
           05  IDATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           MOVE "001" TO IKEY.
           MOVE "ALPHA" TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "BADW1".
           MOVE "002" TO IKEY.
           MOVE "BRAVO" TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "BADW2".
           CLOSE IFILE.
           OPEN INPUT IFILE.
           MOVE "001" TO IKEY.
           READ IFILE INVALID KEY DISPLAY "NOKEY".
           DISPLAY IDATA.
           READ IFILE RECORD AT END DISPLAY "EOF".
           DISPLAY IDATA.
           READ IFILE RECORD AT END DISPLAY "EOF".
           CLOSE IFILE.
           GOBACK.
       END PROGRAM PB5102IMPLNEXT.
      *>--- test
      *> id: pb5525_dynamic_not_at_end_implies_next
      *> rules: [SR-14.9.30.3-9]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> §2023:14.9.30.3 SR9: "If neither the NEXT phrase nor the PREVIOUS
      *> phrase is specified and ACCESS MODE DYNAMIC is specified in the
      *> file control entry for file-name-1, the NEXT phrase is implied if
      *> any of the following phrases is specified: ADVANCING, AT END, or
      *> NOT AT END." So a READ that writes NOT AT END alone on a dynamic
      *> file is the sequential read: the later editions accept it where
      *> COBOL-85 refuses it (§1985:VIII.4.5.3 SR3, §1985:IX.4.5.3 SR5,
      *> COBOL7144; the refusals are pb5525-relative-not-at-end-85 and
      *> pb5525-indexed-not-at-end-85, kb/Work PB5525). For each file the
      *> random read of the first record sets the position, so the NOT AT
      *> END read is the NEXT read: it makes the second record available
      *> and runs its NOT AT END phrase. A compiler that bound it as a
      *> random read would re-read the first record's key and print ALPHA
      *> (or AAAA) twice; one that did not run the phrase prints nothing.
      *> The relative read "moves the relative record number of the record
      *> made available" to RKEY (§2023:14.9.30.4 GR25), so it shows 0002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5525IMPLNEXT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "PB5525IF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY.
           SELECT RFILE ASSIGN TO "PB5525RF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05  IKEY  PIC X(3).
           05  IDATA PIC X(5).
       FD  RFILE.
       01  RREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  RKEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           MOVE "001" TO IKEY.
           MOVE "ALPHA" TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "BADW1".
           MOVE "002" TO IKEY.
           MOVE "BRAVO" TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "BADW2".
           CLOSE IFILE.
           OPEN INPUT IFILE.
           MOVE "001" TO IKEY.
           READ IFILE INVALID KEY DISPLAY "NOKEY".
           DISPLAY IDATA.
           READ IFILE RECORD
               NOT AT END DISPLAY "NEXT " IDATA.
           CLOSE IFILE.
           OPEN OUTPUT RFILE.
           MOVE 1 TO RKEY.
           MOVE "AAAA" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "BADW3".
           MOVE 2 TO RKEY.
           MOVE "BBBB" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "BADW4".
           CLOSE RFILE.
           OPEN INPUT RFILE.
           MOVE 1 TO RKEY.
           READ RFILE INVALID KEY DISPLAY "NOREL".
           DISPLAY RREC.
           READ RFILE RECORD
               NOT AT END DISPLAY "NEXT " RREC " " RKEY.
           CLOSE RFILE.
           GOBACK.
       END PROGRAM PB5525IMPLNEXT.
