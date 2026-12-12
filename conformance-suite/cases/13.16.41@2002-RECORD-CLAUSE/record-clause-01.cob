      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002-record-formats-accepted
      *> rules: [2002-FMT-13.16.41.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.41.1 - the three general formats of the RECORD
      *> clause, each written with every optional word (CONTAINS, IS,
      *> IN, SIZE, CHARACTERS, ON) and again without them, in FD and
      *> SD entries. Only RECORD, VARYING, TO and DEPENDING are
      *> underlined (keys) on the printed page. A refusal of any entry
      *> fails the case; each file is then written and read back.
      *> F1 fmt 1, all words; F2 fmt 1, bare: "AAAA", "BBBB" read back.
      *> F3 fmt 2, FROM/TO/CHARACTERS/DEPENDING ON: WL = 3 when
      *>    "CCCCCC" is written, so 3 bytes go out (§2002:13.16.41.3
      *>    GR13a) and the READ sets WL = 3 (GR15): "03 [CCC]".
      *> F6 fmt 2, no FROM, DEPENDING without ON: the minimum is the
      *>    least record described, R6A's 1 byte (GR9), so WL6 = 5 is
      *>    in range -> "05 [FFFFF]". F5 fmt 2, "RECORD VARYING"
      *>    alone: "EEE".
      *> F4 fmt 3, all words; F8 fmt 3, bare: the 2-byte records "DD"
      *>    and "HH" read back.
      *> S1 SD fmt 1 bare: "ZZZ", "YYY" sorted "YYY", "ZZZ". SV SD
      *>    fmt 2 DEPENDING ON SL: "BBBB" (SL 4)
      *>    and "AA" (SL 2) released, RETURNed in key order with SL set
      *>    (GR15): "AA 02", "BBBB 04".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REC05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2rec01-1.dat".
           SELECT F2 ASSIGN TO "g2rec01-2.dat".
           SELECT F3 ASSIGN TO "g2rec01-3.dat".
           SELECT F4 ASSIGN TO "g2rec01-4.dat".
           SELECT F5 ASSIGN TO "g2rec01-5.dat".
           SELECT F6 ASSIGN TO "g2rec01-6.dat".
           SELECT F8 ASSIGN TO "g2rec01-8.dat".
           SELECT S1 ASSIGN TO "g2rec01-s1.srt".
           SELECT SV ASSIGN TO "g2rec01-sv.srt".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 RECORD CONTAINS 4 CHARACTERS.
       01  R1 PIC X(4).
       FD  F2 RECORD 4.
       01  R2 PIC X(4).
       FD  F3 RECORD IS VARYING IN SIZE FROM 1 TO 6 CHARACTERS
               DEPENDING ON WL.
       01  R3 PIC X(6).
       FD  F6 RECORD VARYING TO 6 DEPENDING WL6.
       01  R6A PIC X(1).
       01  R6 PIC X(6).
       FD  F5 RECORD VARYING.
       01  R5 PIC X(3).
       FD  F4 RECORD CONTAINS 2 TO 6 CHARACTERS.
       01  R4A PIC X(2).
       01  R4B PIC X(6).
       FD  F8 RECORD 2 TO 6.
       01  R8A PIC X(2).
       01  R8B PIC X(6).
       SD  S1 RECORD 3.
       01  S1-REC PIC X(3).
       SD  SV RECORD IS VARYING IN SIZE FROM 2 TO 5 CHARACTERS
               DEPENDING ON SL.
       01  SV-REC.
           05 SV-K PIC X(2).
           05 FILLER PIC X(3).
       WORKING-STORAGE SECTION.
       01  WL  PIC 99 VALUE 3.
       01  WL6 PIC 99 VALUE 5.
       01  SL  PIC 99.
       01  EOF PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2 F3 F4 F5 F6 F8
           MOVE "AAAA" TO R1 WRITE R1
           MOVE "BBBB" TO R2 WRITE R2
           MOVE "CCCCCC" TO R3 WRITE R3
           MOVE "DD" TO R4A WRITE R4A
           MOVE "EEE" TO R5 WRITE R5
           MOVE "FFFFFF" TO R6 WRITE R6
           MOVE "HH" TO R8A WRITE R8A
           CLOSE F1 F2 F3 F4 F5 F6 F8
           OPEN INPUT F1 F2 F3 F4 F5 F6 F8
           MOVE 0 TO WL WL6
           READ F1 READ F2 READ F3 READ F4 READ F5 READ F6 READ F8
           DISPLAY "F1 [" R1 "] F2 [" R2 "]"
           DISPLAY "F3 " WL " [" R3(1:WL) "]"
           DISPLAY "F6 " WL6 " [" R6(1:WL6) "] F5 [" R5 "]"
           DISPLAY "F4 [" R4A "] F8 [" R8A "]"
           CLOSE F1 F2 F3 F4 F5 F6 F8
           SORT S1 ON ASCENDING KEY S1-REC
               INPUT PROCEDURE IS FEED-1 OUTPUT PROCEDURE IS DRAIN-1
           SORT SV ON ASCENDING KEY SV-K
               INPUT PROCEDURE IS FEED-V OUTPUT PROCEDURE IS DRAIN-V
           GOBACK.
       FEED-1.
           MOVE "ZZZ" TO S1-REC RELEASE S1-REC
           MOVE "YYY" TO S1-REC RELEASE S1-REC.
       DRAIN-1.
           MOVE 0 TO EOF
           PERFORM UNTIL EOF = 1
               RETURN S1 AT END MOVE 1 TO EOF
                   NOT AT END DISPLAY "S1 " S1-REC
               END-RETURN
           END-PERFORM.
       FEED-V.
           MOVE "BBBB" TO SV-REC MOVE 4 TO SL RELEASE SV-REC
           MOVE "AA" TO SV-REC MOVE 2 TO SL RELEASE SV-REC.
       DRAIN-V.
           MOVE 0 TO EOF
           PERFORM UNTIL EOF = 1
               MOVE 0 TO SL
               RETURN SV AT END MOVE 1 TO EOF
                   NOT AT END DISPLAY "SV " SV-REC(1:SL) " " SL
               END-RETURN
           END-PERFORM.
       END PROGRAM G2REC05.
      *>--- test
      *> id: g2-record-varying-unstated-max
      *> rules: [2002-GR-13.16.41.3-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.41.3 GR10 "If integer-3 is not specified, the maximum
      *> number of bytes to be contained in any record of the file is equal to
      *> the greatest number of bytes described for a record in that file".
      *> F's RECORD clause gives FROM 5 and no TO. Its two records describe
      *> R1 = 10 bytes and R2 = 5 + 5 x 4 = 25 bytes: §2002:13.16.41.3 GR8
      *> counts "all elementary data items excluding redefinitions and
      *> renamings" and, GR8b, "The maximum number of table elements
      *> described in the record" (OCCURS 1 TO 5). So the maximum is 25.
      *> The size written is the content of data-name-1 L (§2002:13.16.41.3
      *> GR13a), and a size "greater than integer-3" sets EC-I-O-LOGIC-ERROR
      *> and the WRITE is unsuccessful (§2002:13.16.41.3 GR14a), I-O status
      *> 44: "a record that is larger than the largest ... record allowed by
      *> the RECORD IS VARYING clause" (§2002:9.1.12.6).
      *>   L=10, R1's size: W10=00.  L=25, the maximum: W25=00.
      *>   L=26, one past it: W26=44.
      *> A leg fails if the maximum is taken from anything but the greatest
      *> described record: the first record (10, W25 refused), the sum of
      *> all records (35, W26 accepted), or R2 with its table at the
      *> minimum (9, so the greatest is R1's 10 and W25 is refused).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REC10.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2rec10.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 5 CHARACTERS
             DEPENDING ON L.
       01  R1 PIC X(10).
       01  R2.
           05 R2A PIC X(5).
           05 R2T PIC X(4) OCCURS 1 TO 5 DEPENDING ON N.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  L  PIC 99.
       01  N  PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE ALL "A" TO R1
           MOVE 10 TO L
           WRITE R1
           DISPLAY "W10=" FS
           MOVE 5 TO N
           MOVE "BBBBB" TO R2A
           MOVE ALL "C" TO R2T(1) R2T(2) R2T(3) R2T(4) R2T(5)
           MOVE 25 TO L
           WRITE R2
           DISPLAY "W25=" FS
           MOVE 26 TO L
           WRITE R2
           DISPLAY "W26=" FS
           CLOSE F
           GOBACK.
       END PROGRAM G2REC10.
      *>--- test
      *> id: g2-record-contains-odo-maximum-over
      *> rules: [2002-SR-13.16.41.2-2, 2002-GR-13.16.41.3-3]
      *>---
      *> §2002:13.16.41.2 SR2 - "No record description entry for the file
      *> may specify a number of bytes greater than integer-1."  By
      *> §2002:13.16.41.3 GR3 FR's size is 2 (C) plus the maximum of the
      *> variable-length data item, 10 (T OCCURS 1 TO 10), = 12 bytes,
      *> which is greater than integer-1 = 11, so the program is refused
      *> at the RECORD clause.  A compiler that sized FR by its minimum
      *> (3 bytes) would accept it.  The accepted twin, RECORD CONTAINS
      *> 12, is g2-record-contains-odo-maximum.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REC02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2rec02f.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 11 CHARACTERS.
       01  FR.
           05 C  PIC 99.
           05 T  PIC X OCCURS 1 TO 10 DEPENDING ON C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: g2-record-contains-odo-maximum
      *> rules: [2002-SR-13.16.41.2-2, 2002-GR-13.16.41.3-3, 2002-SR-13.16.41.2-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.41.2 SR2 - "No record description entry for the file
      *>   may specify a number of bytes greater than integer-1."
      *> §2002:13.16.41.3 GR3 - the record size is "the sum of the number
      *>   of bytes in all fixed length elementary items plus the sum of
      *>   the maximum number of bytes in any variable-length data item
      *>   subordinate to the record"; §2002:13.16.36.3 GR8: a group with
      *>   a subordinate variable-table OCCURS is a variable-length data
      *>   item.
      *> §2002:13.16.41.2 SR5 - "Data-name-1 shall describe an elementary
      *>   unsigned integer in the working-storage, local-storage, or
      *>   linkage section."
      *> All citations: python scripts/spec/cite.py --check -> OK.
      *> F: RECORD CONTAINS 12. FR = C PIC 99 (2 bytes) + T OCCURS 1 TO
      *>   10 (max 10 bytes) = 12 bytes by GR3, not greater than 12; FR2
      *>   is 5 bytes. So SR2 holds and the program compiles.  The
      *>   refused twin g2-record-contains-odo-maximum-over states 11,
      *>   which is below FR's 12-byte maximum: together they pin the
      *>   size GR3 computes at 12 (not the 3-byte minimum).
      *>   C=10 and T filled "ABCDEFGHIJ"; WRITE, then READ back:
      *>   "F=00 [10ABCDEFGHIJ]".
      *> G: RECORD IS VARYING ... DEPENDING ON WL, WL an elementary
      *>   unsigned integer in working-storage (SR5 holds). WL=5 before
      *>   the WRITE (GR11); after the READ WL holds the bytes read
      *>   (GR15): "G=00 WL=0005 [HELLO]".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REC01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2rec01f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
           SELECT G ASSIGN TO "g2rec01g.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 12 CHARACTERS.
       01  FR.
           05 C  PIC 99.
           05 T  PIC X OCCURS 1 TO 10 DEPENDING ON C.
       01  FR2 PIC X(5).
       FD  G RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
             DEPENDING ON WL.
       01  GR PIC X(20).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       01  WL  PIC 9(4).
       01  K   PIC 99.
       01  SRC PIC X(10) VALUE "ABCDEFGHIJ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE 10 TO C
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 10
               MOVE SRC(K:1) TO T(K)
           END-PERFORM
           WRITE FR
           CLOSE F
           OPEN INPUT F
           MOVE 1 TO C
           READ F
           DISPLAY "F=" FS1 " [" FR "]"
           CLOSE F
           OPEN OUTPUT G
           MOVE "HELLO" TO GR
           MOVE 5 TO WL
           WRITE GR
           CLOSE G
           OPEN INPUT G
           MOVE 0 TO WL
           READ G
           DISPLAY "G=" FS2 " WL=" WL " [" GR(1:WL) "]"
           CLOSE G
           GOBACK.
       END PROGRAM G2REC01.
      *>--- test
      *> id: g2-record-depending-cd-record-item
      *> rules: [2002-SR-13.16.41.2-5]
      *>---
      *> §2002:13.16.41.2 SR5 - "Data-name-1 shall describe an elementary
      *> unsigned integer in the working-storage, local-storage, or
      *> linkage section."  CD-RL is an elementary unsigned integer, but
      *> in a record description entry under the CD entry OUT-CD, in the
      *> communication section (§2002:A.1.1.2), which is none of the
      *> three, so DEPENDING ON CD-RL is refused.  The accepted sibling
      *> (data-name-1 in working-storage) is g2-record-contains-odo-maximum.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REC04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2rec04.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
             DEPENDING ON CD-RL.
       01  R1 PIC X(20).
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-ST
           ERROR KEY IS OUT-EK
           SYMBOLIC DESTINATION IS OUT-DEST.
       01  CD-REC.
           05 CD-RL PIC 9(4).
           05 CD-X1 PIC X(6).
       PROCEDURE DIVISION.
       P-PARA.
           DISPLAY "SHOULD NOT COMPILE".
           STOP RUN.
      *>--- test
      *> id: g2-record-depending-cd-text-length
      *> rules: [2002-SR-13.16.41.2-5]
      *>---
      *> §2002:13.16.41.2 SR5 - "Data-name-1 shall describe an elementary
      *> unsigned integer in the working-storage, local-storage, or
      *> linkage section."  OUT-LEN is the TEXT LENGTH data item the CD
      *> entry OUT-CD describes implicitly, in the communication section,
      *> which is none of the three, so DEPENDING ON OUT-LEN is refused.
      *> The accepted sibling (data-name-1 in working-storage) is
      *> g2-record-contains-odo-maximum.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2REC03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2rec03.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
             DEPENDING ON OUT-LEN.
       01  R1 PIC X(20).
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-ST
           ERROR KEY IS OUT-EK
           SYMBOLIC DESTINATION IS OUT-DEST.
       01  CD-REC.
           05 CD-X1 PIC X(10).
       PROCEDURE DIVISION.
       P-PARA.
           DISPLAY "SHOULD NOT COMPILE".
           STOP RUN.
