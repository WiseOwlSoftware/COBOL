      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2akc01_alternate_keys_as_created
      *> rules: [2002-GR-12.3.4.5.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.5.3 GR3 - "The data description of data-name-1 or
      *> data-name-2 as well as their relative location within a record
      *> shall be the same as that used when the physical file was
      *> created. The number of alternate record keys for the file shall
      *> also be the same as that used when the physical file was
      *> created."  -> cite.py --check "§2002:12.3.4.5.3 GR3" OK
      *> §2002:14.8.26.3 GR8: on OPEN the connector's attributes "are
      *> compared with the fixed file attributes of the physical file";
      *> a mismatch makes the OPEN unsuccessful with '39', the validated
      *> set being the implementor's (cite.py OK). The implementor's set
      *> for INDEXED (docs/conformance DOC-A.1-129 (3)) is the key table:
      *> the number of keys and each key's byte window.
      *> IX-M creates the file: prime M-KEY (bytes 1-4), one alternate
      *> M-ALT (bytes 5-6) WITH DUPLICATES. IX-S states the SAME keys
      *> (GR3 kept); IX-N has no alternate, IX-T two, IX-L the one
      *> alternate at bytes 7-8 (another relative location).
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>   create, two records (K001/BB, K002/AA)  => MAKE 00 00 00
      *>   IX-S agrees: its OPEN succeeds, READ KEY IS S-ALT "AA" gives K002,
      *>   the alternate key built at creation     => SAME 00 K002
      *>   IX-N, IX-T: the number of alternate keys differs
      *>                                           => NONE 39 / TWO 39
      *>   IX-L: the alternate's location differs  => MOVED 39
      *> A leg fails if the agreeing connector is refused or reads by a
      *> key the file was not built on, or if a differing key table
      *> opens (00) and reads through a key the file never had.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2AKC01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-M ASSIGN TO "G2AKC01.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS M-KEY
               ALTERNATE RECORD KEY IS M-ALT WITH DUPLICATES
               FILE STATUS IS M-ST.
           SELECT IX-S ASSIGN TO "G2AKC01.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS S-KEY
               ALTERNATE RECORD KEY IS S-ALT WITH DUPLICATES
               FILE STATUS IS S-ST.
           SELECT IX-N ASSIGN TO "G2AKC01.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS N-KEY
               FILE STATUS IS N-ST.
           SELECT IX-T ASSIGN TO "G2AKC01.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS T-KEY
               ALTERNATE RECORD KEY IS T-ALT WITH DUPLICATES
               ALTERNATE RECORD KEY IS T-AL2 WITH DUPLICATES
               FILE STATUS IS T-ST.
           SELECT IX-L ASSIGN TO "G2AKC01.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS L-KEY
               ALTERNATE RECORD KEY IS L-ALT WITH DUPLICATES
               FILE STATUS IS L-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-M.
       01  M-REC.
           05 M-KEY    PIC X(4).
           05 M-ALT    PIC X(2).
           05 M-DATA   PIC X(4).
       FD  IX-S.
       01  S-REC.
           05 S-KEY    PIC X(4).
           05 S-ALT    PIC X(2).
           05 S-DATA   PIC X(4).
       FD  IX-N.
       01  N-REC.
           05 N-KEY    PIC X(4).
           05 N-DATA   PIC X(6).
       FD  IX-T.
       01  T-REC.
           05 T-KEY    PIC X(4).
           05 T-ALT    PIC X(2).
           05 T-AL2    PIC X(2).
           05 T-DATA   PIC X(2).
       FD  IX-L.
       01  L-REC.
           05 L-KEY    PIC X(4).
           05 L-PAD    PIC X(2).
           05 L-ALT    PIC X(2).
           05 L-DATA   PIC X(2).
       WORKING-STORAGE SECTION.
       01  M-ST        PIC XX.
       01  W1-ST       PIC XX.
       01  W2-ST       PIC XX.
       01  S-ST        PIC XX.
       01  N-ST        PIC XX.
       01  T-ST        PIC XX.
       01  L-ST        PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IX-M.
           MOVE "K001" TO M-KEY. MOVE "BB" TO M-ALT.
           MOVE "ONE " TO M-DATA.
           WRITE M-REC INVALID KEY CONTINUE END-WRITE.
           MOVE M-ST TO W1-ST.
           MOVE "K002" TO M-KEY. MOVE "AA" TO M-ALT.
           MOVE "TWO " TO M-DATA.
           WRITE M-REC INVALID KEY CONTINUE END-WRITE.
           MOVE M-ST TO W2-ST.
           CLOSE IX-M.
           DISPLAY "MAKE " W1-ST " " W2-ST " " M-ST.
           OPEN INPUT IX-S.
           MOVE SPACES TO S-KEY.
           MOVE "AA" TO S-ALT.
           READ IX-S KEY IS S-ALT INVALID KEY CONTINUE END-READ.
           DISPLAY "SAME " S-ST " " S-KEY.
           CLOSE IX-S.
           OPEN INPUT IX-N.
           DISPLAY "NONE " N-ST.
           OPEN INPUT IX-T.
           DISPLAY "TWO " T-ST.
           OPEN INPUT IX-L.
           DISPLAY "MOVED " L-ST.
           GOBACK.
       END PROGRAM G2AKC01.
      *>--- test
      *> id: g2akq01_qualified_key_names
      *> rules: [2002-SR-12.3.4.5.2-1, 2002-SR-12.3.4.12.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.5.2 SR1 - "Data-name-1 and data-name-2 may be
      *> qualified." (ALTERNATE RECORD KEY)
      *>   cite.py --check "§2002:12.3.4.5.2 SR1" -> OK
      *> §2002:12.3.4.12.2 SR1 - "Data-name-1 and data-name-2 may be
      *> qualified." (RECORD KEY)
      *>   cite.py --check "§2002:12.3.4.12.2 SR1" -> OK
      *> Both rules GRANT a form, so this ACCEPTED case writes it:
      *>   RECORD KEY IS PK OF IRB                 (12.3.4.12 data-name-1)
      *>   ALTERNATE RECORD KEY IS AK OF IRB ...   (12.3.4.5 data-name-1)
      *>   ALTERNATE RECORD KEY IS SK SOURCE IS S1 OF IRB S2 OF IRB
      *>                                           (12.3.4.5 data-name-2)
      *>   READ ... KEY IS PK OF IRB / AK OF IRB   (the same keys)
      *> The qualification is load-bearing: the decoy record IRA is
      *> declared FIRST and holds PK, AK, S1 and S2 at OTHER byte
      *> positions (IRB: PK 1-3, AK 4-5, S1 6, S2 7; IRA: S2 1, S1 2,
      *> AK 3-4, PK 8-10), so a compiler that ignored the qualifier, or
      *> took the first declaration, keys the file on different bytes.
      *> Derived (each line can fail):
      *>  W1..W3: the three WRITEs succeed. Record 2 repeats AK "AA",
      *>   a key WITH DUPLICATES: §2002:9.1.12.1 "the record just
      *>   written created a duplicate key value for at least one
      *>   alternate record key for which duplicates are allowed" ->
      *>   "02"; records 1 and 3 -> "00". SK (no DUPLICATES) is the
      *>   concatenation S1,S2 (§2002:12.3.4.5.3 GR2 "Record-key-name-1
      *>   defines a record key consisting of the concatenation of all
      *>   occurrences of data-name-2 in the order specified"): XY, ZW,
      *>   QR, unique. Keyed on IRA's S1,S2 it would be "00" each time,
      *>   a duplicate -> "22" (§2002:9.1.12.4).
      *>  N1..N3: OPEN INPUT makes the prime key the key of reference
      *>   (§2002:14.8.26.3 GR12); READ NEXT returns records ascending
      *>   by PK OF IRB: 001, 002, 003. Keyed on IRA's PK (900, 800,
      *>   700) the order would be reversed.
      *>  PK: READ KEY IS PK OF IRB with PK "002" -> 002AAZW800
      *>   (§2002:14.8.29.3 GR27, GR29).
      *>  AK1: AK "BB" -> 003BBQR700. AK2: AK "AA" -> 001AAXY900, "the
      *>   first record in a sequence of duplicates that was released"
      *>   (§2002:14.8.29.3 GR29). IRA's AK bytes hold 1A/2A/3B: no
      *>   record would match, "23".
      *>  SK: S1 "Z", S2 "W" -> key "ZW" -> 002AAZW800.
      *> File IY writes the RECORD KEY SOURCE form with qualified
      *> data-name-2: RECORD KEY IS RN SOURCE IS T1 OF IYB T2 OF IYB.
      *> Decoy IYA, declared first, holds T2 in byte 1 and T1 in byte
      *> 2; IYB holds T1 in byte 1 and T2 in byte 2.
      *>  Y1, Y2: records "BA22" then "AB11" written -> "00" each
      *>   (prime keys "BA" and "AB" unique).
      *>  Y3, Y4: READ NEXT by the prime key RN = T1,T2 of IYB
      *>   (§2002:12.3.4.12.3 GR2) ascends AB11 then BA22. Keyed on
      *>   IYA's bytes (T1,T2 = byte 2, byte 1: "AB" for BA22, "BA" for
      *>   AB11) the order would be BA22, AB11.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2AKQ01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "G2AKQ01.IDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK OF IRB
               ALTERNATE RECORD KEY IS AK OF IRB WITH DUPLICATES
               ALTERNATE RECORD KEY IS SK SOURCE IS S1 OF IRB S2 OF IRB
               FILE STATUS IS IFS.
           SELECT IY ASSIGN TO "G2AKQ01.IDY"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS RN SOURCE IS T1 OF IYB T2 OF IYB
               FILE STATUS IS YFS.
       DATA DIVISION.
       FILE SECTION.
       FD IX.
       01 IRA.
          05 S2 PIC X(1).
          05 S1 PIC X(1).
          05 AK PIC X(2).
          05 FILLER PIC X(3).
          05 PK PIC X(3).
       01 IRB.
          05 PK PIC X(3).
          05 AK PIC X(2).
          05 S1 PIC X(1).
          05 S2 PIC X(1).
          05 TL PIC X(3).
       FD IY.
       01 IYA.
          05 T2 PIC X(1).
          05 T1 PIC X(1).
          05 FILLER PIC X(2).
       01 IYB.
          05 T1 PIC X(1).
          05 T2 PIC X(1).
          05 YD PIC X(2).
       WORKING-STORAGE SECTION.
       01 IFS PIC XX.
       01 YFS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IX
           MOVE "001AAXY900" TO IRB WRITE IRB
           DISPLAY "W1 " IFS
           MOVE "002AAZW800" TO IRB WRITE IRB
           DISPLAY "W2 " IFS
           MOVE "003BBQR700" TO IRB WRITE IRB
           DISPLAY "W3 " IFS
           CLOSE IX
           OPEN INPUT IX
           READ IX NEXT
           DISPLAY "N1 " IFS " " IRB
           READ IX NEXT
           DISPLAY "N2 " IFS " " IRB
           READ IX NEXT
           DISPLAY "N3 " IFS " " IRB
           MOVE SPACES TO IRB
           MOVE "002" TO PK OF IRB
           READ IX KEY IS PK OF IRB
           DISPLAY "PK " IFS " " IRB
           MOVE SPACES TO IRB
           MOVE "BB" TO AK OF IRB
           READ IX KEY IS AK OF IRB
           DISPLAY "AK1 " IFS " " IRB
           MOVE SPACES TO IRB
           MOVE "AA" TO AK OF IRB
           READ IX KEY IS AK OF IRB
           DISPLAY "AK2 " IFS " " IRB
           MOVE SPACES TO IRB
           MOVE "Z" TO S1 OF IRB
           MOVE "W" TO S2 OF IRB
           READ IX KEY IS SK
           DISPLAY "SK " IFS " " IRB
           CLOSE IX
           OPEN OUTPUT IY
           MOVE "BA22" TO IYB WRITE IYB
           DISPLAY "Y1 " YFS
           MOVE "AB11" TO IYB WRITE IYB
           DISPLAY "Y2 " YFS
           CLOSE IY
           OPEN INPUT IY
           READ IY NEXT
           DISPLAY "Y3 " YFS " " IYB
           READ IY NEXT
           DISPLAY "Y4 " YFS " " IYB
           CLOSE IY
           GOBACK.
       END PROGRAM G2AKQ01.
