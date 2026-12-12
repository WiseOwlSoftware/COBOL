      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1276_record_contains_sizes_file
      *> rules: [GR-13.18.43.4-1, GR-13.18.43.4-2, GR-13.18.43.4-6, DOC-A.1-146]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1276 -- a Format 1 RECORD CONTAINS integer-1 SIZES THE FILE, on an
      *> FD and on an SD alike. Until PB1276 integer-1 was stored only for a report
      *> file's line width, and every connector was sized from the largest record
      *> description, so two 10-byte WRITEs under RECORD CONTAINS 20 made ONE 20-byte
      *> record, and a sort file under RECORD CONTAINS 20 cut each record to 10.
      *>
      *> RULES (each run through scripts/spec/cite.py --check) --
      *>   13.18.43.4 GR6  "Integer-1 specifies the number of bytes contained in
      *>                   each record in the file".
      *>   13.18.43.3 SR3  "No record description entry for the file may specify a
      *>                   number of bytes greater than integer-1" -- so a SMALLER
      *>                   description (R1, SRT-REC: 10 bytes) is legal.
      *>   14.9.40.4 GR7   a USING record shorter than the sort file's fixed length
      *>                   is space filled; a record OF that length is released as
      *>                   it is, and GR16 writes it to the GIVING file unchanged.
      *>
      *> DERIVATION --
      *>   W1/W2=00        two successful WRITEs (9.1.13.2 item 1).
      *>   F2 reads R2     F2's implied Format 1 is 20 bytes (13.18.43.4 GR5 a), the
      *>                   same size GR6 gives every record of F1, so F2 reads TWO
      *>                   records, each beginning with the ten characters WRITE R1
      *>                   sent. Positions 11-20 are not shown: no record
      *>                   description of F1 describes them.
      *>   RECORDS= 2, and the third READ is at end: FS=10 (9.1.13.4 item 1 a).
      *>   F1 reads R1     the same two records through F1 itself: R1 is their
      *>                   first ten bytes.
      *>   OUT=            SORT SRT (fixed length 20 by GR6) of two 20-byte USING
      *>                   records, ascending on SK: each GIVING record is the whole
      *>                   20-byte USING record (GR7/GR16), AAAA first.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1276RC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1276rc1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT F2 ASSIGN TO "pb1276rc1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT FIN ASSIGN TO "pb1276rc2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FOUT ASSIGN TO "pb1276rc3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SRT ASSIGN TO "pb1276rc4.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 RECORD CONTAINS 20 CHARACTERS.
       01  R1 PIC X(10).
       FD  F2.
       01  R2 PIC X(20).
       FD  FIN.
       01  IN-REC PIC X(20).
       FD  FOUT.
       01  OUT-REC PIC X(20).
       SD  SRT RECORD CONTAINS 20 CHARACTERS.
       01  SRT-REC.
           05 SK PIC X(4).
           05 SV PIC X(6).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  N PIC 99 VALUE 0.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "ABCDEFGHIJ" TO R1
           WRITE R1
           DISPLAY "W1=" FS
           MOVE "KLMNOPQRST" TO R1
           WRITE R1
           DISPLAY "W2=" FS
           CLOSE F1
           OPEN INPUT F2
           READ F2 AT END CONTINUE END-READ
           PERFORM UNTIL FS NOT = "00"
               ADD 1 TO N
               DISPLAY "R2=[" R2 (1:10) "]"
               READ F2 AT END CONTINUE END-READ
           END-PERFORM
           MOVE N TO N-E
           DISPLAY "RECORDS=" N-E " FS=" FS
           CLOSE F2
           OPEN INPUT F1
           READ F1 AT END CONTINUE END-READ
           PERFORM UNTIL FS NOT = "00"
               DISPLAY "R1=[" R1 "]"
               READ F1 AT END CONTINUE END-READ
           END-PERFORM
           CLOSE F1
           OPEN OUTPUT FIN
           MOVE "BBBB222222tail-two  " TO IN-REC
           WRITE IN-REC
           MOVE "AAAA111111tail-one  " TO IN-REC
           WRITE IN-REC
           CLOSE FIN
           SORT SRT ON ASCENDING KEY SK USING FIN GIVING FOUT
           OPEN INPUT FOUT
           READ FOUT AT END CONTINUE END-READ
           DISPLAY "OUT=[" OUT-REC "]"
           READ FOUT AT END CONTINUE END-READ
           DISPLAY "OUT=[" OUT-REC "]"
           CLOSE FOUT
           EXIT PROGRAM.
       END PROGRAM PB1276RC.
      *>--- test
      *> id: pb5785_read_into_varying_depending_larger
      *> rules: [GR-13.18.43.4-16, GR-14.9.30.4-14, GR-9.1.13.2-3]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> READ ... INTO of a RECORD IS VARYING ... DEPENDING ON file whose record descriptions (6 and 10
      *> positions) are all shorter than the clause's maximum (20) and than the record read (15).
      *> §1985:VII.3.8.4 GR11: the DEPENDING ON item "will indicate the number of character positions in the
      *>   record just read" (§2023:13.18.43.4 GR15).
      *> §1985:VII.3.8.4 GR12: "the number of character positions in the current record that participate as
      *>   the sending data items in the implicit MOVE statement is determined by the following conditions" -
      *>   the DEPENDING ON item's content (§2023:13.18.43.4 GR16a, so all 15 positions are sent.
      *> A 15-position record lies inside the clause's 2 TO 20, so the status is 00.
      *> EXPECTED OUTPUT, derived: FS=00 DR=15 W=[ABCDEFGHIJKLMNO     ] (fifteen positions sent, the rest of W
      *>   space-filled, the implied move being an alphanumeric group move) R10=[ABCDEFGHIJ] (the record
      *>   area's ten-position description).
      *> Each leg can fail: the compiler once moved only ten positions under a DEPENDING ON value of 15.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5785B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "PB5785B.DAT".
           SELECT FR ASSIGN TO "PB5785B.DAT" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD FW RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
             DEPENDING ON DW.
       01 RW PIC X(20).
       FD FR RECORD IS VARYING IN SIZE FROM 2 TO 20 CHARACTERS
             DEPENDING ON DR.
       01 R6 PIC X(6).
       01 R10 PIC X(10).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 DW PIC 99.
       01 DR PIC 99.
       01 W PIC X(20).
       01  DR-E PIC Z9.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT FW.
           MOVE "ABCDEFGHIJKLMNOPQRST" TO RW.
           MOVE 15 TO DW.
           WRITE RW.
           CLOSE FW.
           OPEN INPUT FR.
           MOVE ALL "*" TO W.
           READ FR INTO W AT END DISPLAY "EOF".
           MOVE DR TO DR-E
           DISPLAY "FS=" FS " DR=" DR-E " W=[" W "] R10=[" R10 "]".
           CLOSE FR.
           EXIT PROGRAM.
       END PROGRAM PB5785B.
      *>--- test
      *> id: l1c23_record_format3_variable
      *> rules: [GR-13.18.43.4-18, DOC-A.1-148, GR-13.18.43.4-17]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:13.18.43.4 18) and 17) (DOC-A.1-148) — format 3 record sizes come from each description
      *> GR18: "When format 3 of the RECORD clause is used, integer-4 and integer-5 refer to the minimum
      *>   number of bytes in the smallest size record and the maximum number of bytes in the largest
      *>   size record, respectively. However, in this case, the size of each record is completely
      *>   defined in the record description entry."
      *>   cite.py: OK  §2023:13.18.43.4 GR18  (General rules)
      *> GR17: "It is implementor defined whether format 3 of the RECORD clause produces fixed-length
      *>   records or variable-length records."   cite.py: OK  §2023:13.18.43.4 GR17  (General rules)
      *>   docs/CONFORMANCE.md DOC-A.1-148 documents the choice: VARIABLE-length -- "each WRITE or
      *>   REWRITE writes the record named in the statement at that record's own size, and a READ
      *>   delivers the size that was written -- records are NEVER padded to integer-5".
      *> Observation: F3 (format 3, CONTAINS 5 TO 10) writes R3A (5 bytes) and R3B (10 bytes).  The same
      *> physical file is then read through G3, a format 2 VARYING 5 TO 10 file whose DEPENDING item LG
      *> receives each record's size (§2023:13.18.43.4 GR15: "after the successful execution of a READ or
      *> RETURN statement for the file, the contents of the data item referenced by data-name-1 will
      *> indicate the number of bytes in the record just read"; cite.py: OK  §2023:13.18.43.4 GR15).
      *> EXPECTED OUTPUT, derived:
      *>   WA 00 / WB 00       both WRITEs succeed (5 and 10 lie in 5..10).
      *>   G 00 L= 5 [ABCDE]   GR18: R3A's size is its own description's, 5 bytes; under the
      *>                       documented variable choice it is not padded to integer-5 (a FIXED
      *>                       choice would read back L=10 here).
      *>   G 00 L=10 [FGHIJKLMNO]  R3B's own size, 10 bytes.
      *>   G 10                end of file after exactly two records.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23P3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F3 ASSIGN TO "L1C23F3.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS3.
           SELECT G3 ASSIGN TO "L1C23F3.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSG.
       DATA DIVISION.
       FILE SECTION.
       FD  F3
           RECORD CONTAINS 5 TO 10 CHARACTERS.
       01  R3A PIC X(5).
       01  R3B PIC X(10).
       FD  G3
           RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS
               DEPENDING ON LG.
       01  RG PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS3 PIC XX.
       01  FSG PIC XX.
       01  LG PIC 99.
       01  LG-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F3
           MOVE "ABCDE" TO R3A
           WRITE R3A
           DISPLAY "WA " FS3
           MOVE "FGHIJKLMNO" TO R3B
           WRITE R3B
           DISPLAY "WB " FS3
           CLOSE F3
           OPEN INPUT G3
           READ G3 AT END CONTINUE END-READ
           MOVE LG TO LG-E
           DISPLAY "G " FSG " L=" LG-E " [" RG (1:LG) "]"
           READ G3 AT END CONTINUE END-READ
           MOVE LG TO LG-E
           DISPLAY "G " FSG " L=" LG-E " [" RG (1:LG) "]"
           READ G3 AT END
               CONTINUE
           END-READ
           DISPLAY "G " FSG
           CLOSE G3
           EXIT PROGRAM.
       END PROGRAM L1C23P3.
      *>--- test
      *> id: pb5197_record_contains_range_binds_2002
      *> rules: [GR-13.18.43.4-19]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5197 - a WRITE outside RECORD CONTAINS integer-4 TO integer-5 is unsuccessful, from COBOL-2002.
      *>
      *> §2023:13.18.43.4 GR19 (cite.py --check OK): "If the number of bytes in the logical record to be written is
      *> less than integer-4 or greater than integer-5, the following occurs: a) If a REWRITE or WRITE statement is
      *> being executed, the EC-I-O-LOGIC-ERROR exception condition is set to exist and the execution of the REWRITE
      *> or WRITE statement is unsuccessful."  The I-O status of a boundary violation is '44' (§2023:9.1.13.7 GR4).
      *> §2002:13.16.41.3 GR19a (cite.py --check OK) carries the same rule, so it holds from COBOL-2002; §1985:VII.1.3.5
      *> and §1985:VII.3.8.4 GR14 do not (see the COBOL-85 twin in the VII.1.3 LANGUAGE-CONCEPTS 1985 directory).
      *>
      *> FD FX is 3 TO 5: RX2 (2 bytes) 44, RX4 (4 bytes) 00, RX6 (6 bytes) 44.  Only the 4-byte record reaches the
      *> file, so the read-back through the Format 2 file GX (2 TO 6) finds exactly one record of size 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5197A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "PB5197A.DAT" FILE STATUS IS ST.
           SELECT GX ASSIGN TO "PB5197A.DAT" FILE STATUS IS SG.
       DATA DIVISION.
       FILE SECTION.
       FD  FX RECORD CONTAINS 3 TO 5 CHARACTERS.
       01  RX2 PIC X(2).
       01  RX4 PIC X(4).
       01  RX6 PIC X(6).
       FD  GX RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
               DEPENDING ON LG.
       01  RG PIC X(6).
       WORKING-STORAGE SECTION.
       01  ST PIC XX VALUE "XX".
       01  SG PIC XX VALUE "XX".
       01  LG PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FX.
           MOVE "XX" TO ST. MOVE "22" TO RX2. WRITE RX2.
           DISPLAY "WRITE 2 UNDER 3 TO 5 " ST.
           MOVE "XX" TO ST. MOVE "4444" TO RX4. WRITE RX4.
           DISPLAY "WRITE 4 UNDER 3 TO 5 " ST.
           MOVE "XX" TO ST. MOVE "666666" TO RX6. WRITE RX6.
           DISPLAY "WRITE 6 UNDER 3 TO 5 " ST.
           CLOSE FX.
           OPEN INPUT GX.
           READ GX AT END CONTINUE END-READ.
           DISPLAY "G " SG " L=" LG " [" RG (1:LG) "]".
           READ GX AT END CONTINUE END-READ.
           DISPLAY "G " SG.
           CLOSE GX.
           GOBACK.
       END PROGRAM PB5197A.
      *>--- test
      *> id: pb3256_fd_record_size_redefiners_add_nothing
      *> rules: [GR-13.18.43.4-5, GR-13.18.44.4-1, GR-14.9.30.4-14]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3256. FD F has no RECORD clause, so its record
      *> size is that of its largest record description entry
      *> (§2023:13.18.43.4 GR5a). Every record is 4 bytes: in RC,
      *> CR and CB REDEFINES CA, and a redefiner's storage starts at
      *> the first bit of the item it redefines (§2023:13.18.44.4
      *> GR1), so neither adds to RC's size. The compiler once
      *> counted both and gave F a 12-byte record.
      *> G writes one 6-byte record "12AB56" to the same physical
      *> file. The implementor's fixed-length record sequential
      *> format carries no record length on the medium
      *> (docs/CONFORMANCE.md DOC-A.1-146), so F reads the 6 bytes
      *> as one full 4-byte record and a short final record of 2.
      *> §2023:14.9.30.4 GR14: a record shorter than the minimum is
      *> read successfully with I-O status '04', the area to the
      *> right of the bytes read undefined (only RA(1:2) is shown).
      *> Expected: R1 00 12AB, R2 04 56, then the AT END phrase
      *> with '10' (the declarative does not run), then a READ with
      *> no AT END phrase after the end, '46', which runs the USE
      *> declarative. At a 12-byte record the first READ is the
      *> short one: R1 04 12AB, then AT END on the second READ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3256A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "PB3256A.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F ASSIGN TO "PB3256A.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  G.
       01  GR PIC X(6).
       FD  F.
       01  RA PIC X(4).
       01  RG.
           05 RG-1 PIC 99.
           05 RG-1X REDEFINES RG-1 PIC XX.
           05 RG-2 PIC XX.
       01  RC.
           05 CA PIC X(4).
           05 CR REDEFINES CA PIC X(4).
           05 CB REDEFINES CA.
              10 CB-1 PIC X(2).
              10 CB-2 PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       F-ERR-1.
           DISPLAY "DECL " FS.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT G.
           MOVE "12AB56" TO GR.
           WRITE GR.
           CLOSE G.
           OPEN INPUT F.
           READ F AT END DISPLAY "EOF-1 " FS.
           DISPLAY "R1 " FS " " RA.
           READ F AT END DISPLAY "EOF-2 " FS.
           DISPLAY "R2 " FS " " RA(1:2).
           READ F AT END DISPLAY "AT END " FS.
           READ F.
           DISPLAY "R4 " FS.
           CLOSE F.
           GOBACK.
       END PROGRAM PB3256A.
      *>--- test
      *> id: pb322_release_short_record_fixed_sd
      *> rules: [GR-13.18.43.4-5, GR-14.9.32.4-6, DOC-A.1-147]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB322 F - THE SIZE OF THE RECORDS OF A SORT-MERGE FILE WITH NO RECORD CLAUSE, AND WHAT A RELEASE OF A
      *> SHORTER RECORD DESCRIPTION SENDS.
      *>   cite.py --check 13.18.43.4 "If the RECORD clause is not specified, an implicit format 1 or format 2 RECORD
      *>     clause is assumed to be specified." -> OK §2023:13.18.43.4 GR5   (the implementor chooses; WiseOwl COBOL implies
      *>     format 1 unless a record description is variable-length: docs/CONFORMANCE.md DOC-A.1-147)
      *>   cite.py --check 13.18.43.4 "If format 1 is implied, integer-1 shall be the record size of the largest record
      *>     description entry in this file description entry." -> OK §2023:13.18.43.4 GR5a
      *>   cite.py --check 14.9.32.4 "If the number of bytes to be released to the sort operation is greater than the
      *>     number of bytes in record-name-1, the content of the bytes that extend beyond the end of record-name-1 are
      *>     undefined." -> OK §2023:14.9.32.4 GR6    (Annex A.2 item 45)
      *> The SD has two record descriptions, A (4 bytes) and B (10 bytes), and no RECORD clause. The implied Format 1 gives
      *> EVERY record of the sort file the largest description's size, 10 bytes, so RELEASE A releases 10 bytes: record
      *> A's four, and six bytes GR6 leaves undefined. WiseOwl COBOL's determination is the one WRITE and REWRITE make
      *> (D-WRT1, docs/CONFORMANCE.md §3): position n past the end of record-name-1 is position n of the record area
      *> the level-1 entries implicitly redefine (§2023:13.18.33.4 GR3), so the bytes are what B holds. (Before the change the
      *> sort file held a 4-byte and a 10-byte record, and a GIVING file received `AAAA` followed by SPACES.)
      *> WHY EACH LEG CAN FAIL (expected values derived from the rules, not copied from a run):
      *>   1  an INPUT PROCEDURE releases "AAAAZZZZZZ" through A (B is set first, so the area holds it), "DDDDDDDDDD"
      *>      through B and "BBBBYYYYYY" through A; GIVING OU (10-byte records). Ascending on the first four bytes:
      *>      AAAAZZZZZZ, BBBBYYYYYY, DDDDDDDDDD. A release at record A's own size would put `AAAA      ` first.
      *>   2  the same three records, an OUTPUT PROCEDURE RETURNing each and displaying the 10-byte area B: the same three
      *>      lines (RETURN makes the record available in the whole area, §2023:13.18.33.4 GR3).
      *>   3  RELEASE A FROM F4 moves F4 ("CCCC") into A first (§2023:14.9.32.4 GR4a and then releases, so with B holding
      *>      "QQQQQQQQQQ" before the MOVE the record is CCCCQQQQQQ.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB322F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb322f.tmp".
           SELECT OU ASSIGN TO "pb322fo.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 A.
          05 AK PIC X(4).
       01 B PIC X(10).
       FD OU.
       01 OU-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 F4 PIC X(4) VALUE "CCCC".
       01 OK-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN.
           SORT SW ASCENDING KEY AK INPUT PROCEDURE IS FEED GIVING OU
           OPEN INPUT OU
           PERFORM 3 TIMES
               READ OU AT END CONTINUE END-READ
               DISPLAY "1 [" OU-REC "]"
           END-PERFORM
           CLOSE OU
           SORT SW ASCENDING KEY AK INPUT PROCEDURE IS FEED
                OUTPUT PROCEDURE IS DRAIN3
           SORT SW ASCENDING KEY AK INPUT PROCEDURE IS FEED-FROM
                OUTPUT PROCEDURE IS DRAIN1
           EXIT PROGRAM.
       FEED SECTION.
       FEED-1.
           MOVE "AAAAZZZZZZ" TO B
           RELEASE A
           MOVE "DDDDDDDDDD" TO B
           RELEASE B
           MOVE "BBBBYYYYYY" TO B
           RELEASE A.
       FEED-FROM SECTION.
       FEED-FROM-1.
           MOVE "QQQQQQQQQQ" TO B
           RELEASE A FROM F4.
       DRAIN3 SECTION.
       DRAIN3-1.
           PERFORM 3 TIMES
               RETURN SW AT END MOVE "Y" TO OK-FLAG END-RETURN
               DISPLAY "2 [" B "]"
           END-PERFORM.
       DRAIN1 SECTION.
       DRAIN1-1.
           RETURN SW AT END MOVE "Y" TO OK-FLAG END-RETURN
           DISPLAY "3 [" B "]".
       END PROGRAM PB322F.
      *>--- test
      *> id: pb5785_read_into_record_clause_larger
      *> rules: [GR-13.18.43.4-6, GR-14.9.30.4-14, GR-9.1.13.2-3]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> READ ... INTO where the RECORD clause sizes the record LARGER than the only record description.
      *> §1985:VII.3.8.3 SR1 ("No record description entry for the file may specify a number of character
      *>   positions greater than integer-1") and §2023:13.18.43.3 SR3 ("No record description entry for the
      *>   file may specify a number of bytes greater than integer-1") allow a shorter description.
      *> §1985:VII.3.8.4 GR3: "Integer-1 specifies the number of character positions contained in each record
      *>   in the file" (§2023:13.18.43.4 GR6: "Integer-1 specifies the number of bytes contained in each
      *>   record in the file"), so each record is 12 positions.
      *> §1985:VII.4.4.4 GR8b: "The size of the current record is determined by rules specified in the RECORD
      *>   clause" (§2023:14.9.30.4 GR4 b: the same sentence), so READ INTO moves all 12 positions.
      *> A record of the size the clause states conforms to the file's fixed attributes: no length conflict, so
      *> the status is 00 and not 04 (§1985:VII.1.3.5 GRL2.1b, §2023:9.1.13.2, I-O status 04).
      *> EXPECTED OUTPUT, derived: the file holds one record ABCDEFGHIJKL.
      *>   FS=00 W=[ABCDEFGHIJKL] RR=[ABCDE]   the record area RR holds the leading five positions.
      *> Each leg can fail: the compiler once moved the five-position description (W=[ABCDE       ]).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5785A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "PB5785A.DAT".
           SELECT FR ASSIGN TO "PB5785A.DAT" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD FW.
       01 RW PIC X(12).
       FD FR RECORD CONTAINS 12 CHARACTERS.
       01 RR PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 W PIC X(12).
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT FW.
           MOVE "ABCDEFGHIJKL" TO RW.
           WRITE RW.
           CLOSE FW.
           OPEN INPUT FR.
           MOVE ALL "*" TO W.
           READ FR INTO W AT END DISPLAY "EOF".
           DISPLAY "FS=" FS " W=[" W "] RR=[" RR "]".
           CLOSE FR.
           EXIT PROGRAM.
       END PROGRAM PB5785A.
      *>--- test
      *> id: pb5785_read_into_record_clause_short_final
      *> rules: [GR-13.18.43.4-6, GR-14.9.30.4-14, GR-9.1.13.2-3]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> READ ... INTO of a SHORT FINAL record where the RECORD clause (12) sizes the record above the only
      *> record description (5): the abnormal (status 04) path of the PB5785 connector-image arm.
      *> §1985:VII.3.8.4 GR3 / §2023:13.18.43.4 GR6: each record is 12 positions, so the 19-byte file holds one
      *>   whole 12-position record and 7 positions left over.
      *> §1985:VII.1.3.5 status 04 / §2023:14.9.30.4 GR14: a READ whose record length does not conform to the
      *>   file's fixed attributes is successful with status 04; the record read is the 7 positions that remain,
      *>   and INTO moves those 7 positions (the receiving item pads with spaces).
      *> EXPECTED OUTPUT, derived: file ABCDEFGHIJKLMNOPQRS.
      *>   1 FS=00 W=[ABCDEFGHIJKL]   a whole record
      *>   2 FS=04 W=[MNOPQRS     ]   the 7 positions left, moved and padded
      *>   3 FS=10                    end of file
      *> Each leg can fail: the area image or a clause-sized window of the connector record gives another W.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5785D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "PB5785D.DAT".
           SELECT FR ASSIGN TO "PB5785D.DAT" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD FW.
       01 RW PIC X(19).
       FD FR RECORD CONTAINS 12 CHARACTERS.
       01 RR PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 W PIC X(12).
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT FW.
           MOVE "ABCDEFGHIJKLMNOPQRS" TO RW.
           WRITE RW.
           CLOSE FW.
           OPEN INPUT FR.
           MOVE ALL "*" TO W.
           READ FR INTO W AT END DISPLAY "EOF".
           DISPLAY "1 FS=" FS " W=[" W "]".
           MOVE ALL "*" TO W.
           READ FR INTO W AT END DISPLAY "EOF".
           DISPLAY "2 FS=" FS " W=[" W "]".
           READ FR INTO W AT END DISPLAY "3 FS=" FS.
           CLOSE FR.
           EXIT PROGRAM.
       END PROGRAM PB5785D.
      *>--- test
      *> id: pb5785_relative_read_return_into_larger
      *> rules: [GR-13.18.43.4-6, GR-14.9.30.4-14, GR-9.1.13.2-3]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> The keyed READ ... INTO (relative organization) and the SORT's RETURN ... INTO, where the RECORD clause
      *> sizes the record larger than the only record description: the rule of
      *> pb5785_read_into_record_clause_larger, through the other two arms of the implicit move.
      *> §1985:VII.3.8.4 GR3 / §2023:13.18.43.4 GR6: each record has the clause's size, 12.
      *> §1985:VII.4.4.4 GR8b / §2023:14.9.30.4 GR4 b and §2023:14.9.34.4 GR5 b (sized "by rules specified for the RECORD clause"): the current record, sized by
      *>   the RECORD clause, is what INTO moves.
      *> EXPECTED OUTPUT, derived: the relative file's record and the sorted record are both ABCDEFGHIJKL.
      *> Each leg can fail: the five-position description cut either move to W=[ABCDE       ].
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5785C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "PB5785C.DAT" ORGANIZATION RELATIVE
               ACCESS SEQUENTIAL.
           SELECT FR ASSIGN TO "PB5785C.DAT" ORGANIZATION RELATIVE
               ACCESS SEQUENTIAL FILE STATUS IS FS.
           SELECT SF ASSIGN TO "PB5785C.WRK".
       DATA DIVISION.
       FILE SECTION.
       FD FW RECORD CONTAINS 12 CHARACTERS.
       01 RW PIC X(12).
       FD FR RECORD CONTAINS 12 CHARACTERS.
       01 RR PIC X(5).
       SD SF RECORD CONTAINS 12 CHARACTERS.
       01 SR PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 W PIC X(12).
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       P0.
           OPEN OUTPUT FW.
           MOVE "ABCDEFGHIJKL" TO RW.
           WRITE RW INVALID KEY DISPLAY "INVALID".
           CLOSE FW.
           OPEN INPUT FR.
           MOVE ALL "*" TO W.
           READ FR INTO W AT END DISPLAY "EOF".
           DISPLAY "REL FS=" FS " W=[" W "]".
           CLOSE FR.
           SORT SF ON ASCENDING KEY SR
               USING FR OUTPUT PROCEDURE IS OUTP.
           EXIT PROGRAM.
       OUTP SECTION.
       O1.
           MOVE ALL "*" TO W.
           RETURN SF INTO W AT END DISPLAY "EOF".
           DISPLAY "RET W=[" W "]".
       END PROGRAM PB5785C.
      *>--- test
      *> id: pb721-record-varying-above-maximum
      *> rules: [SR-13.18.43.3-4]
      *> portable: unverified
      *>---
      *> ISO 13.18.43.3 SR4, the SECOND of the rule's two obligations: "... NOR records
      *> that contain a greater number of bytes than that specified by integer-3."
      *> F-REC describes 20 bytes where the clause states integer-3 = 5. The largest size
      *> a record description describes is 13.18.43.4 GR8 b)'s - every occurs-depending
      *> table at its MAXIMUM occurrence count.
      *> The clause itself is well-formed (SR5 holds: 5 is greater than 1) and the lower
      *> arm is satisfied (20 is not fewer than 1), so this program witnesses SR4's upper
      *> arm ALONE - the pair with pb721-record-varying-below-minimum is what proves the
      *> single printed sentence got TWO screens and not one. kb/Work PB721.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB721SR4HI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb721sr4hi.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 5 DEPENDING ON WS-LEN.
       01 F-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F
           CLOSE F
           STOP RUN.
      *>--- test
      *> id: pb721-record-varying-below-minimum
      *> rules: [SR-13.18.43.3-4]
      *> portable: unverified
      *>---
      *> ISO 13.18.43.3 SR4, the FIRST of the rule's two obligations: "Record
      *> descriptions for the file shall describe neither records that contain a LESSER
      *> number of bytes than that specified by integer-2 nor records that contain a
      *> greater number of bytes than that specified by integer-3." F-REC describes 5
      *> bytes where the clause states integer-2 = 10. The smallest size a record
      *> description describes is 13.18.43.4 GR8 a)'s - every occurs-depending table at
      *> its MINIMUM occurrence count - and F-REC has no table, so it is simply 5.
      *> The clause itself is well-formed here (SR5 holds: 20 is greater than 10), so
      *> this program witnesses SR4's lower arm ALONE. kb/Work PB721.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB721SR4LO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb721sr4lo.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 10 TO 20 DEPENDING ON WS-LEN.
       01 F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F
           CLOSE F
           STOP RUN.
      *>--- test
      *> id: pb721-record-varying-equal-bounds
      *> rules: [SR-13.18.43.3-5]
      *> portable: unverified
      *>---
      *> ISO 13.18.43.3 SR5 again, on the boundary that a ">=" reading would wave
      *> through: "Integer-3 shall be greater than integer-2" - GREATER, not "greater than
      *> or equal to", and the standard writes the weaker relation explicitly where it
      *> means it (SR7 two rules later: "Integer-2 shall be greater than or EQUAL TO
      *> zero"). FROM 5 TO 5 is therefore not conforming source, and a fixed-size file is
      *> written in the Format 1 clause instead.
      *> This case exists because the equal-bounds arm is exactly where an off-by-one
      *> screen passes its own inverted-range test and still ships wrong. kb/Work PB721.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB721SR5EQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb721sr5eq.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 5 TO 5 DEPENDING ON WS-LEN.
       01 F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F
           CLOSE F
           STOP RUN.
