      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2col03-national-literal-alphabet-key-declined
      *> rules: [2002-GR-12.3.4.6.3-3]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.6.3 GR3 - "A national collating sequence referenced
      *> by alphabet-name-2 applies to any record keys of class national"
      *>   cite.py --check "§2002:12.3.4.6.3 GR3" (the quote) -> OK
      *> GR3 is observable only through a national alphabet that orders
      *> differently from the native national sequence (GR5), and at
      *> 2002 that is an alphabet defined by literals (§2002:12.2.6.2
      *> SR14c) or by LOCALE. Collating an indexed file's keys by such
      *> an alphabet is processor-dependent: §2002:B.3 item 27 ("The
      *> capability of specifying a collating sequence for primary and
      *> alternate keys of an indexed file", cite.py --check
      *> "§2002:B.3" -> OK), and §2002:3.1.5 lets an implementation
      *> not claim it. WiseOwl does not claim it for a national key, so
      *> this entry is DECLINED BY NAME (COBOL1584, at line 36) and
      *> never accepted inert. Were it provided, READ NEXT would give
      *> Z M A. A NATIVE or UCS-4 alphabet-name-2 is accepted, and it is
      *> the native national sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2COL03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NREV FOR NATIONAL IS N"Z" N"M" N"A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "g2col03.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-FS
               COLLATING SEQUENCE FOR NATIONAL IS NREV.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC N(1).
       WORKING-STORAGE SECTION.
       01 WS-FS  PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IXF
           MOVE N"M" TO IX-KEY WRITE IX-REC
           MOVE N"A" TO IX-KEY WRITE IX-REC
           MOVE N"Z" TO IX-KEY WRITE IX-REC
           CLOSE IXF
           OPEN INPUT IXF
           PERFORM 3 TIMES
             READ IXF NEXT AT END DISPLAY "EOF" END-READ
             DISPLAY FUNCTION DISPLAY-OF(IX-KEY)
           END-PERFORM
           CLOSE IXF
           STOP RUN.
      *>--- test
      *> id: g2col03_national_alphabet_name_2
      *> rules: [2002-GR-12.3.4.6.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.6.3 GR3 - "A national collating sequence
      *> referenced by alphabet-name-2 applies to any record keys of
      *> class national, whether primary or alternate, not specified in
      *> a key-level format of another COLLATING SEQUENCE clause in the
      *> file control entry."  -> cite.py OK §2002:12.3.4.6.3 GR3
      *> The file-level clause is the Format 1 form IS alphabet-name-1
      *> alphabet-name-2: COLLATING SEQUENCE IS REV NU, where REV is an
      *> alphanumeric alphabet (Z first) and NU is ALPHABET NU FOR
      *> NATIONAL IS UCS-4. §2002:12.2.6.3 GR7f: "The collating sequence
      *> referenced by the UCS-4 phrase is defined by the order in which
      *> characters appear in ISO/IEC 10646-1 followed by the order in
      *> which characters appear in ISO/IEC 10646-2"
      *>   -> cite.py OK §2002:12.2.6.3 GR7f
      *> so under NU the national characters A, M, Z order A < M < Z.
      *> §2002:12.3.4.6.3 GR2 gives REV to the alphanumeric key GA only
      *>   -> cite.py OK §2002:12.3.4.6.3 GR2
      *> Keys: GK national prime, GN national alternate, GA
      *> alphanumeric alternate. Records, in the order written:
      *>   tag 1: GK "M", GN "Z", GA "A"
      *>   tag 2: GK "Z", GN "A", GA "M"
      *>   tag 3: GK "A", GN "M", GA "Z"
      *> Sequential order is ascending in the key of reference by the
      *> file's collating sequence (§2002:14.8.29.3 GR18). Derived:
      *>   W1..W3 00 (all key values distinct);
      *>   SN, SX 00: START KEY IS NOT LESS THAN the lowest value of the
      *>   key's own sequence (N"A" under NU, "Z" under REV) finds a
      *>   record, the comparison made "according to the collating
      *>   sequence of the file" (§2002:14.8.37.3 GR17e), and the key
      *>   becomes the key of reference (GR16);
      *>   P: prime GK by NU (A M Z)        -> tags 3 1 2
      *>   N: alternate GN by NU (A M Z)    -> tags 2 3 1
      *>   X: alternate GA by REV (Z M A)   -> tags 3 2 1
      *> Each walk can fail: had REV reached a national key, P would be
      *> 2 1 3 and N 1 3 2; had NU reached GA, X would be 1 2 3.
      *> Not observable here: the key-level exclusion in GR3 (every
      *> national alphabet this processor accepts orders the 65,536
      *> single-position characters as UCS-4 does, docs/conformance/7/
      *> DOC-A.1-188.md).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2COL04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA"
           ALPHABET NU FOR NATIONAL IS UCS-4.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "G2COL04.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS GK
               ALTERNATE RECORD KEY IS GN
               ALTERNATE RECORD KEY IS GA
               COLLATING SEQUENCE IS REV NU
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD G.
       01 GR.
          05 GK PIC N(1).
          05 GN PIC N(1).
          05 GA PIC X(1).
          05 GT PIC X(1).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT G
           MOVE N"M" TO GK MOVE N"Z" TO GN MOVE "A" TO GA
           MOVE "1" TO GT WRITE GR
           DISPLAY "W1 " FS
           MOVE N"Z" TO GK MOVE N"A" TO GN MOVE "M" TO GA
           MOVE "2" TO GT WRITE GR
           DISPLAY "W2 " FS
           MOVE N"A" TO GK MOVE N"M" TO GN MOVE "Z" TO GA
           MOVE "3" TO GT WRITE GR
           DISPLAY "W3 " FS
           CLOSE G
           OPEN INPUT G
           READ G NEXT DISPLAY "P " GT " " FS
           READ G NEXT DISPLAY "P " GT " " FS
           READ G NEXT DISPLAY "P " GT " " FS
           MOVE N"A" TO GN
           START G KEY IS NOT LESS THAN GN
           DISPLAY "SN " FS
           READ G NEXT DISPLAY "N " GT " " FS
           READ G NEXT DISPLAY "N " GT " " FS
           READ G NEXT DISPLAY "N " GT " " FS
           MOVE "Z" TO GA
           START G KEY IS NOT LESS THAN GA
           DISPLAY "SX " FS
           READ G NEXT DISPLAY "X " GT " " FS
           READ G NEXT DISPLAY "X " GT " " FS
           READ G NEXT DISPLAY "X " GT " " FS
           CLOSE G
           GOBACK.
       END PROGRAM G2COL04.
      *>--- test
      *> id: g2col01_one_file_level_clause
      *> rules: [2002-SR-12.3.4.6.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.6.2 SR3 - "Only one file-level format COLLATING
      *> SEQUENCE clause may be specified in one file control entry."
      *>   cite.py --check "§2002:12.3.4.6.2 SR3" (the sentence) -> OK
      *> The rule GRANTS one file-level clause per entry (and limits it
      *> to one), so this ACCEPTED case writes exactly one file-level
      *> clause, beside a key-level (Format 2) clause, which SR3 does
      *> not count; g2col02_two_file_level_clauses is the refusal of a
      *> second file-level clause.
      *> §2002:12.3.4.6.3 GR2: "An alphanumeric collating sequence
      *> referenced by alphabet-name-1 applies to any record keys of
      *> class alphanumeric, whether primary or alternate, not specified
      *> in a key-level format of another COLLATING SEQUENCE clause"
      *>   -> cite.py OK §2002:12.3.4.6.3 GR2
      *> §2002:12.3.4.6.3 GR6: "Alphabet-name-3 applies to record keys
      *> identified by data-name-1 or record-key-name-1"
      *>   -> cite.py OK §2002:12.3.4.6.3 GR6
      *> §2002:12.2.6.3 GR7k 3: native characters not in the literal
      *> phrase "shall assume a position in the collating sequence that
      *> is greater than that of the highest character specified"
      *>   -> cite.py OK §2002:12.2.6.3 GR7k
      *> §2002:12.3.4.4.3 GR2c: sequential order "is ascending within a
      *> given key of reference according to the collating sequence for
      *> that key"  -> cite.py OK §2002:12.3.4.4.3 GR2c
      *> DERIVATION OF THE EXPECTED OUTPUT: REV is Z < Y < X < (every
      *> other character, native order), so A follows X. The prime key
      *> IX-KEY takes REV (GR2); the alternate key IX-ALT names its own
      *> key-level clause with NAT (NATIVE), so it takes native (GR6).
      *> Records AA, XX, ZZ (key letter = alternate letter).
      *>   READ NEXT on the prime key          => P:ZZ / P:XX / P:AA
      *>   START on IX-ALT >= LOW-VALUE, READ NEXT on the alternate key
      *>                                       => A:AA / A:XX / A:ZZ
      *> A leg fails if the entry is refused, if the file-level sequence
      *> is not applied to the prime key (P:AA first), or if it is
      *> wrongly applied to the key-level alternate key (A:ZZ first).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2COL01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" "Y" "X"
           ALPHABET NAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "G2COL01.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT
               COLLATING SEQUENCE IS REV
               COLLATING SEQUENCE OF IX-ALT IS NAT
               FILE STATUS IS IX-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  IX-KEY  PIC X.
           05  IX-ALT  PIC X.
       WORKING-STORAGE SECTION.
       01  IX-ST       PIC XX.
       01  WS-EOF      PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IXF.
           MOVE "AA" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W? " IX-ST END-WRITE.
           MOVE "XX" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W? " IX-ST END-WRITE.
           MOVE "ZZ" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W? " IX-ST END-WRITE.
           CLOSE IXF.
           OPEN INPUT IXF.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ IXF NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "P:" IX-REC
               END-READ
           END-PERFORM.
           MOVE LOW-VALUE TO IX-ALT.
           START IXF KEY IS NOT LESS THAN IX-ALT
               INVALID KEY DISPLAY "S? " IX-ST
           END-START.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ IXF NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "A:" IX-REC
               END-READ
           END-PERFORM.
           CLOSE IXF.
           GOBACK.
       END PROGRAM G2COL01.
      *>--- test
      *> id: g2col02_two_file_level_clauses
      *> rules: [2002-SR-12.3.4.6.2-3]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.6.2 SR3 - "Only one file-level format COLLATING
      *> SEQUENCE clause may be specified in one file control entry."
      *>   cite.py --check "§2002:12.3.4.6.2 SR3" (the sentence) -> OK
      *> The limiting half of SR3, beside the accepted
      *> g2col01_one_file_level_clause: this entry writes TWO file-level
      *> (Format 1) clauses, one in the IS alphabet-name-1 form and one
      *> in the FOR ALPHANUMERIC IS form, so it is refused (COBOL1582,
      *> reported at line 28). With either clause removed it is the
      *> legal shape g2col01 shows accepted at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2COL02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" "Y" "X"
           ALPHABET NAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "G2COL02.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS IX-KEY
               COLLATING SEQUENCE IS REV
               COLLATING SEQUENCE FOR ALPHANUMERIC IS NAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  IX-KEY  PIC X.
           05  IX-VAL  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IXF.
           CLOSE IXF.
           STOP RUN.
