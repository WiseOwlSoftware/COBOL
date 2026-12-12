      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-start-relative-no-key
      *> rules: [2002-GR-14.8.37.3-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.37.3 GR8 - "If the KEY phrase is omitted, the
      *> START statement behaves as though KEY IS EQUAL TO data-name-1
      *> had been specified, where data-name-1 is the name of the key
      *> specified in the RELATIVE KEY clause associated with
      *> file-name-1."
      *> The file holds relative records 1, 3 and 4 (2 is absent).
      *> EXPECTED, derived from GR8 with GR9 a)/c) and 9.1.12:
      *>  A1 S=00, A2 R003 - RK=3, START RELF (no KEY) = KEY IS
      *>     EQUAL TO RK: record 3 satisfies it, the file position
      *>     indicator is set to 3 (GR9 a)), I-O status 00
      *>     (§2002:9.1.12.1); READ NEXT returns record 3.
      *>  B1 IK S=23 - RK=2: no record has key EQUAL to 2, so the
      *>     invalid key condition exists (GR9 c)); of the invalid-key
      *>     statuses (§2002:9.1.12.4) only 23 a) (record does not
      *>     exist) applies. A START that defaulted to GREATER OR EQUAL
      *>     would succeed at record 3 instead; one that defaulted to
      *>     FIRST would succeed at record 1 in A1/A2 (R001).
      *>  DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2STR08.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "g2str08.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD RELF.
       01 RREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RELF.
           MOVE 1 TO RK. MOVE "R001" TO RREC. WRITE RREC.
           MOVE 3 TO RK. MOVE "R003" TO RREC. WRITE RREC.
           MOVE 4 TO RK. MOVE "R004" TO RREC. WRITE RREC.
           CLOSE RELF.
           OPEN INPUT RELF.
           MOVE 3 TO RK.
           START RELF
               INVALID KEY DISPLAY "A1 IK S=" FS
               NOT INVALID KEY DISPLAY "A1 S=" FS
           END-START.
           READ RELF NEXT.
           DISPLAY "A2 " RREC.
           MOVE 2 TO RK.
           START RELF
               INVALID KEY DISPLAY "B1 IK S=" FS
               NOT INVALID KEY DISPLAY "B1 S=" FS
           END-START.
           CLOSE RELF.
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM G2STR08.
      *>--- test
      *> id: g2-start-qualified-key
      *> rules: [2002-SR-14.8.37.2-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.37.2 SR4 - "Data-name-1 or record-key-name-1 may be
      *> qualified." Each KEY data-name below is qualified, and the
      *> qualification is load-bearing: a second item of the same name
      *> holds a different value.
      *>  . indexed: RECORD KEY K OF R; START IF1 KEY IS EQUAL TO
      *>    K OF R, with K OF W = "A" and K OF R = "B";
      *>  . relative: RELATIVE KEY RK OF RKG (§2002:12.3.4.13.2 SR1
      *>    "Data-name-1 may be qualified."), the data item the KEY
      *>    phrase must name (§2002:14.8.37.2 SR5); START RF1 KEY IS
      *>    EQUAL TO RK OF RKG, with RK OF RKG = 2 and RK OF OTH = 3;
      *>  . record-key-name-1: RECORD KEY KN SOURCE IS K1 K2 on IF2,
      *>    the SOURCE-phrase key SR7 requires, named qualified-
      *>    record-key-name (§2002:8.4.1.1.1 Format 6) KN OF IF2, and
      *>    IF3 declares a second record-key-name KN, so unqualified
      *>    KN would be ambiguous. KN is the concatenation K1,K2
      *>    (§2002:12.3.4.12.3 GR2): record "1XA" has key "A1", record
      *>    "2YB" has key "B2"; K1 = "B", K2 = "2" sets up "B2" (GR17
      *>    a), b): the length of record-key-name-1).
      *> EXPECTED, derived from §2002:14.8.37.3 GR17 (indexed) and GR9
      *> a) (relative), I-O status 00 (§2002:9.1.12.1), the following
      *> READ NEXT using the position established (GR16, GR9 a)):
      *>  I S=00 B2 - positioned at key "B", never at "A1";
      *>  K S=00 2YB - positioned at key "B2", never at "1XA";
      *>  R S=00 R002 - positioned at record 2, never at 3;
      *>  DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2STR04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "g2str04i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K OF R
               FILE STATUS IS FS.
           SELECT IF2 ASSIGN TO "g2str04k.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS KN SOURCE IS K1 K2
               FILE STATUS IS FS.
           SELECT IF3 ASSIGN TO "g2str04x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS KN SOURCE IS K3
               FILE STATUS IS FS.
           SELECT RF1 ASSIGN TO "g2str04r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK OF RKG
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD IF1.
       01 R.
          05 K PIC X.
          05 D PIC X.
       FD IF2.
       01 R2.
          05 K2 PIC X.
          05 D2 PIC X.
          05 K1 PIC X.
       FD IF3.
       01 R3.
          05 K3 PIC X.
       FD RF1.
       01 RREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 W.
          05 K PIC X.
       01 RKG.
          05 RK PIC 9(4).
       01 OTH.
          05 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IF1.
           MOVE "A1" TO R. WRITE R.
           MOVE "B2" TO R. WRITE R.
           CLOSE IF1.
           OPEN INPUT IF1.
           MOVE "A" TO K OF W.
           MOVE "B" TO K OF R.
           START IF1 KEY IS EQUAL TO K OF R.
           DISPLAY "I S=" FS WITH NO ADVANCING.
           READ IF1 NEXT.
           DISPLAY " " R.
           CLOSE IF1.
           OPEN OUTPUT IF2.
           MOVE "1XA" TO R2. WRITE R2.
           MOVE "2YB" TO R2. WRITE R2.
           CLOSE IF2.
           OPEN INPUT IF2.
           MOVE "B" TO K1. MOVE "2" TO K2.
           START IF2 KEY IS EQUAL TO KN OF IF2.
           DISPLAY "K S=" FS WITH NO ADVANCING.
           READ IF2 NEXT.
           DISPLAY " " R2.
           CLOSE IF2.
           OPEN OUTPUT RF1.
           MOVE 1 TO RK OF RKG. MOVE "R001" TO RREC. WRITE RREC.
           MOVE 2 TO RK OF RKG. MOVE "R002" TO RREC. WRITE RREC.
           MOVE 3 TO RK OF RKG. MOVE "R003" TO RREC. WRITE RREC.
           CLOSE RF1.
           OPEN INPUT RF1.
           MOVE 2 TO RK OF RKG.
           MOVE 3 TO RK OF OTH.
           START RF1 KEY IS EQUAL TO RK OF RKG.
           DISPLAY "R S=" FS WITH NO ADVANCING.
           READ RF1 NEXT.
           DISPLAY " " RREC.
           CLOSE RF1.
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM G2STR04.
      *>--- test
      *> id: g2-start-generic-over-source-key
      *> rules: [2002-SR-14.8.37.2-6]
      *> portable: unverified
      *>---
      *> §2002:14.8.37.2 SR6 - for indexed files data-name-1 "shall
      *> reference either" a) a prime or alternate record key, or b) an
      *> item whose leftmost character position "corresponds to the
      *> leftmost character position of a prime or alternate record key
      *> that is associated with file-name-1 and that is defined without
      *> the SOURCE phrase in the RECORD KEY clause or ALTERNATE RECORD
      *> KEY clause".  -> cite.py OK §2002:14.8.37.2 SR6
      *> G1 begins at the leftmost character position of S1, the first
      *> data-name-2 of the alternate key SK, which IS defined with the
      *> SOURCE phrase; it is no prime or alternate record key itself
      *> (SR6 a), and the only key it lines up with is a SOURCE key, so
      *> b) 1. excludes it. Same class, category and usage and shorter
      *> than SK, so only the SOURCE exclusion is violated. Refused at
      *> the START statement (COBOL0862). With KEY IS = SK, or a key
      *> without SOURCE under G1, it is the legal shape
      *> pb354_start_generic_key_ok shows accepted at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRCG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "G2SRCG.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS SK SOURCE IS S1 S2
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 PK  PIC X(3).
          05 S1  PIC X(2).
          05 S2  PIC X(2).
       01 IX-GEN.
          05 FILLER PIC X(3).
          05 G1  PIC X(1).
          05 FILLER PIC X(3).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IXF
           MOVE "A" TO G1
           START IXF KEY IS = G1
               INVALID KEY DISPLAY "INV"
           END-START
           CLOSE IXF
           STOP RUN.
      *>--- test
      *> id: g2st02-start-numeric-national-at-national-key
      *> rules: [2002-SR-14.8.37.2-6]
      *> portable: unverified
      *>---
      *> §2002:14.8.37.2 SR6 - an indexed START's data-name-1 that is not
      *>   itself a record key shall have "the same class, category, and
      *>   usage as that record key". NUM2 PIC 9(2) USAGE NATIONAL begins
      *>   at the leftmost position of the alternate key NK PIC N(6) and
      *>   shares its usage, but it is category and class numeric
      *>   (§2002:8.5.2.9 GR1; kb/Work PB5625 reading B) where NK is
      *>   national, so the START at line 38 is refused. This refusal
      *>   stands beside the accepted case g2st01-indexed-key-operand-
      *>   length; it is not the closing witness.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ST02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2st02.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS NK.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  REC.
           05  PK              PIC X(6).
           05  NK              PIC N(6).
           05  NK-R REDEFINES NK.
               10  NUM2        PIC 9(2) USAGE NATIONAL.
               10  FILLER      PIC N(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT F1
           START F1 KEY = NUM2
           CLOSE F1
           STOP RUN.
      *>--- test
      *> id: g2st01-indexed-key-operand-length
      *> rules: [2002-SR-14.8.37.2-6, 2002-GR-14.8.37.3-13]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> An indexed file with prime key PK PIC X(6) and alternate key NK
      *>   PIC N(6); four records R1..R4 (PK and NK AAX001, ABX002, ABY003,
      *>   BBB004). After each START a READ NEXT shows the record
      *>   positioned at (§2002:14.8.37.3 GR16, GR17e).
      *> §2002:14.8.37.2 SR6 - data-name-1 "shall reference either: a) A
      *>   data item specified as a prime or alternate record key" or b) an
      *>   item at the leftmost position of a key defined without SOURCE,
      *>   "It has the same class, category, and usage as that record key",
      *>   "Its length is not greater than the length of that record key."
      *>   Each form is ACCEPTED and positions:
      *>   SR6-PK   a) the prime key, KEY = "ABY003"          -> R3
      *>   SR6-NK   a) the alternate key NK, KEY >= N"ABX000" -> R2
      *>   SR6-PK3  b) PK3 PIC X(3) at PK's leftmost, KEY = "ABY" -> R3
      *>   SR6-NK2  b) NK2 PIC N(2) at NK's leftmost, KEY > N"AB" -> R4
      *> §2002:14.8.37.3 GR13 - with LENGTH, "If data-name-1 or record-key-
      *>   name-1 is of class alphanumeric, arithmetic-expression-1 is the
      *>   number of alphanumeric character positions; if ... of class
      *>   national, arithmetic-expression-1 is the number of national
      *>   character positions."
      *>   LEN-ALN  KEY = PK WITH LENGTH 2, PK "ABZZZZ": the first two
      *>            characters "AB" -> R2 (one position would give R1);
      *>   LEN-NAT  KEY = NK WITH LENGTH 2, NK N"ABZZZZ": two national
      *>            characters "AB" -> R2; counting 2 as bytes (one
      *>            national character "A") would give R1;
      *>   LEN-NAT6 KEY = NK WITH LENGTH 6, NK N"ABY003": the whole key
      *>            -> R3;
      *>   LEN-NAT7 KEY = NK WITH LENGTH 7: NK is 6 national character
      *>            positions, so 7 exceeds the key's length and GR14 makes
      *>            the START unsuccessful with I-O status 23 (counted in
      *>            bytes, 12, it would be accepted).
      *> Refused beside it (not the closing witness): a PIC 9(2) USAGE
      *>   NATIONAL item at NK's leftmost, class and category numeric
      *>   (§2002:8.5.2.9 GR1; kb/Work PB5625 reading B) against a key
      *>   of class and category national (SR6b item 2),
      *>   g2st02-start-numeric-national-at-national-key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ST01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2st01-indexed-key-operand-length.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS NK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  REC.
           05  PK              PIC X(6).
           05  PK-R REDEFINES PK.
               10  PK3         PIC X(3).
               10  FILLER      PIC X(3).
           05  NK              PIC N(6).
           05  NK-R REDEFINES NK.
               10  NK2         PIC N(2).
               10  FILLER      PIC N(4).
           05  TG              PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS                  PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "AAX001" TO PK  MOVE N"AAX001" TO NK
           MOVE "R1" TO TG  WRITE REC
           MOVE "ABX002" TO PK  MOVE N"ABX002" TO NK
           MOVE "R2" TO TG  WRITE REC
           MOVE "ABY003" TO PK  MOVE N"ABY003" TO NK
           MOVE "R3" TO TG  WRITE REC
           MOVE "BBB004" TO PK  MOVE N"BBB004" TO NK
           MOVE "R4" TO TG  WRITE REC
           CLOSE F1
           OPEN INPUT F1
           MOVE "ABY003" TO PK
           START F1 KEY = PK
           PERFORM SHOW-NEXT
           DISPLAY "SR6-PK=" TG
           MOVE N"ABX000" TO NK
           START F1 KEY >= NK
           PERFORM SHOW-NEXT
           DISPLAY "SR6-NK=" TG
           MOVE "ABY" TO PK3
           START F1 KEY = PK3
           PERFORM SHOW-NEXT
           DISPLAY "SR6-PK3=" TG
           MOVE N"AB" TO NK2
           START F1 KEY > NK2
           PERFORM SHOW-NEXT
           DISPLAY "SR6-NK2=" TG
           MOVE "ABZZZZ" TO PK
           START F1 KEY = PK WITH LENGTH 2
           PERFORM SHOW-NEXT
           DISPLAY "LEN-ALN=" TG
           MOVE N"ABZZZZ" TO NK
           START F1 KEY = NK WITH LENGTH 2
           PERFORM SHOW-NEXT
           DISPLAY "LEN-NAT=" TG
           MOVE N"ABY003" TO NK
           START F1 KEY = NK WITH LENGTH 6
           PERFORM SHOW-NEXT
           DISPLAY "LEN-NAT6=" TG
           MOVE N"ABY003" TO NK
           START F1 KEY = NK WITH LENGTH 7
               INVALID KEY DISPLAY "LEN-NAT7=INVALID FS=" FS
               NOT INVALID KEY DISPLAY "LEN-NAT7=VALID FS=" FS
           END-START
           CLOSE F1
           GOBACK.
       SHOW-NEXT.
           IF FS NOT = "00"
               DISPLAY "START-FS=" FS
               MOVE "--" TO TG
           ELSE
               READ F1 NEXT RECORD
                   AT END MOVE "EOF" TO TG
               END-READ
           END-IF.
       END PROGRAM G2ST01.
