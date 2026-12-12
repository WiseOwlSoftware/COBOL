*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1075-character-classification-for-repeated
*> rules: [FMT-12.4.5.7.2]
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1075CC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. X
    CHARACTER CLASSIFICATION FOR NATIONAL IS LOC1 FOR NATIONAL IS LOC1.
SPECIAL-NAMES.
    LOCALE LOC1 IS "C".
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb1075-code-set-for-repeated
*> rules: [FMT-12.4.5.7.2]
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1075CS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL1 IS NATIVE.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "f1.tmp" ORGANIZATION IS LINE SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F1 CODE-SET FOR ALPHANUMERIC IS AL1 FOR ALPHANUMERIC IS AL1.
01 R1 PIC X(2).
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb1075-file-collating-for-repeated
*> rules: [FMT-12.4.5.7.2]
*> portable: unverified
*>---
      *> THE SAME FOR PHRASE TWICE IN A FILE-LEVEL COLLATING SEQUENCE CLAUSE (kb/Work PB1075).
      *> ISO/IEC 1989:2023 §2023:12.4.5.7.2 Format 1 encloses FOR ALPHANUMERIC / FOR NATIONAL in
      *> choice indicators, and §2023:5.2.6.4: "any single alternative may be specified only
      *> once". The second phrase used to win in silence (REV was dropped for DREV); now
      *> COBOL2104, through the one reader the four clauses printing this pair share.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1075FR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" THRU "A"
           ALPHABET DREV IS "A" THRU "Z".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "pb1075fr.dat"
               ORGANIZATION INDEXED ACCESS MODE DYNAMIC
               RECORD KEY IS IX-KEY
               COLLATING SEQUENCE FOR ALPHANUMERIC IS REV
                                  FOR ALPHANUMERIC IS DREV.
       DATA DIVISION.
       FILE SECTION.
       FD IX.
       01 IX-REC.
          05 IX-KEY PIC X.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
*>--- test
*> id: pb1075-program-collating-for-repeated
*> rules: [FMT-12.4.5.7.2]
*> portable: unverified
*>---
      *> ISO 5.2.6.4: within braces that enclose choice indicators "one or more of the alternatives
      *> contained within the choice indicators shall be specified, but any single alternative shall be
      *> specified only once". The FOR ALPHANUMERIC / FOR NATIONAL pair of every COLLATING SEQUENCE
      *> brace is such a group, read by ONE reader (CollatingAlphabetPair, kb/Work PB1075): a repeated
      *> alternative is refused COBOL2104 instead of the last one silently winning.
      *> NEGATIVE (sibling arm): OBJECT-COMPUTER PROGRAM COLLATING SEQUENCE (12.3.6.2) repeats FOR
      *> NATIONAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1075N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NAT1
                                      FOR NATIONAL IS NAT1.
       SPECIAL-NAMES.
           ALPHABET NAT1 FOR NATIONAL IS NATIVE.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb1075-sort-collating-for-repeated
*> rules: [FMT-12.4.5.7.2]
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1075SORT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL1 IS NATIVE.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SF ASSIGN TO "sf.tmp".
DATA DIVISION.
FILE SECTION.
SD SF.
01 SR.
   05 SK PIC X(2).
WORKING-STORAGE SECTION.
PROCEDURE DIVISION.
MAIN.
    SORT SF ON ASCENDING KEY SK
        COLLATING SEQUENCE FOR ALPHANUMERIC IS AL1 FOR ALPHANUMERIC IS AL1
        INPUT PROCEDURE IS INP OUTPUT PROCEDURE IS OUTP.
    STOP RUN.
INP.
    RELEASE SR.
OUTP.
    RETURN SF AT END CONTINUE END-RETURN.
*>--- test
*> id: pb1075_collating_qualified_key
*> rules: [FMT-12.4.5.7.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> A KEY-LEVEL COLLATING SEQUENCE CLAUSE NAMES A QUALIFIED KEY (kb/Work PB1075).
      *> ISO/IEC 1989:2023 §2023:12.4.5.7.2 Format 2: COLLATING SEQUENCE OF {data-name-1 |
      *> record-key-name-1}... IS alphabet-name-3. data-name-1 is a user-defined word, and
      *> §2023:8.4.2.2.1 makes qualification the way it is made unique — IX-KEY is declared in
      *> both files' records here, so `OF IX-KEY IN IX-REC` is the natural spelling. It was a
      *> parse error (COBOL0312 unexpected 'IN').
      *> Expected, by the rules: REV orders "Z" first and "A" last (§2023:12.3.7.4 GR7: the THROUGH
      *> phrase "is assigned a successive ascending position in the collating sequence being
      *> specified", literal-1 first); §2023:12.4.5.7.4 GR6 "Alphabet-name-3 applies to record
      *> keys identified by data-name-1", so IX's keys ascend Z, M, A. START ... NOT LESS THAN
      *> "Z" positions at the first record and READ NEXT then returns ZZZ, MMM, AAA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1075QK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" THRU "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "pb1075ix.dat"
               ORGANIZATION INDEXED ACCESS MODE DYNAMIC
               RECORD KEY IS IX-KEY IN IX-REC
               COLLATING SEQUENCE OF IX-KEY IN IX-REC IS REV.
           SELECT IY ASSIGN TO "pb1075iy.dat"
               ORGANIZATION INDEXED ACCESS MODE DYNAMIC
               RECORD KEY IS IX-KEY IN IY-REC.
       DATA DIVISION.
       FILE SECTION.
       FD IX.
       01 IX-REC.
          05 IX-KEY PIC X.
          05 IX-DAT PIC X(3).
       FD IY.
       01 IY-REC.
          05 IX-KEY PIC X.
          05 IY-DAT PIC X(3).
       PROCEDURE DIVISION.
           OPEN OUTPUT IX
           MOVE "A" TO IX-KEY IN IX-REC
           MOVE "AAA" TO IX-DAT
           WRITE IX-REC
           MOVE "M" TO IX-KEY IN IX-REC
           MOVE "MMM" TO IX-DAT
           WRITE IX-REC
           MOVE "Z" TO IX-KEY IN IX-REC
           MOVE "ZZZ" TO IX-DAT
           WRITE IX-REC
           CLOSE IX
           OPEN INPUT IX
           MOVE "Z" TO IX-KEY IN IX-REC
           START IX KEY NOT LESS THAN IX-KEY IN IX-REC
           PERFORM 3 TIMES
               READ IX NEXT
               DISPLAY IX-DAT
           END-PERFORM
           CLOSE IX
           GOBACK.
END PROGRAM PB1075QK.
*>--- test
*> id: pb3331_locale_key_sequence_fixed_at_open
*> rules: [GR-12.4.5.7.4-1, GR-14.9.27.4-10, GR-12.3.7.4-7]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB3331 (review w1123b R1-1) — an indexed file's key collating sequence is a FIXED FILE ATTRIBUTE
      *> (ISO §2023:12.4.5.7.4 GR1: "Each collating sequence is a fixed file attribute and the collating sequence is set
      *> upon the successful execution of an OPEN statement that creates the physical file"). The key here is
      *> ordered by ALPHABET CUR IS LOCALE with no locale-name, which §2023:12.3.7.4 GR7e defines by "the locale that
      *> is current at the time the collating sequence is used at runtime"; the file is created under the root
      *> locale (the harness pins the user default to the root), so its order is the root's for its existence.
      *> What each line proves:
      *>   C / O1 / W   — the file is created and opened under the root; seven WRITEs succeed.
      *>   R            — after SET LOCALE LC_COLLATE TO ES, every present key is still found ('00', NOT INVALID KEY
      *>                  taken) and an absent one is '23' with INVALID KEY taken (the order did not move).
      *>   S / N / E    — START NOT LESS THAN "n" and READ NEXT walk the ROOT order (n-tilde is a secondary variant
      *>                  of n there: na, n~a, nb, n~b, nz, oa, ob = 1 4 2 5 3 6 7), never the Spanish one
      *>                  (1 2 3 4 5 6 7); the eighth READ NEXT is '10' with AT END taken.
      *>   O2           — re-opened while ES is current, the connector's sequence differs from the file's fixed one:
      *>                  §2023:14.9.27.4 GR10's file attribute conflict, '39' (FILE STATUS present, no declarative:
      *>                  execution continues).
      *>   O3 / M       — back under the user default (the root), the OPEN succeeds and the walk is the root order.
      *> Non-ASCII appears only inside literals (UTF-8 source); every DISPLAY is ASCII.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3331LK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET CUR IS LOCALE
           LOCALE ES IS "es-ES".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb3331lk.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               COLLATING SEQUENCE IS CUR
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K            PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS              PIC XX.
       01  I               PIC 9.
       01  J               PIC 9.
       01  LINE-OUT        PIC X(40).
       01  P               PIC 99.
       01  BRANCH          PIC X.
       01  KS.
           05 FILLER       PIC X(2) VALUE "na".
           05 FILLER       PIC X(2) VALUE "nb".
           05 FILLER       PIC X(2) VALUE "nz".
           05 FILLER       PIC X(2) VALUE "ña".
           05 FILLER       PIC X(2) VALUE "ñb".
           05 FILLER       PIC X(2) VALUE "oa".
           05 FILLER       PIC X(2) VALUE "ob".
       01  KT REDEFINES KS.
           05 KE           PIC X(2) OCCURS 7.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           CLOSE F
           DISPLAY "C " FS
           OPEN I-O F
           DISPLAY "O1 " FS
           MOVE SPACES TO LINE-OUT
           MOVE 1 TO P
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 7
               MOVE KE(I) TO K
               WRITE R
               STRING FS " " DELIMITED BY SIZE INTO LINE-OUT WITH POINTER P
           END-PERFORM
           DISPLAY "W " LINE-OUT(1:P - 2)
           SET LOCALE LC_COLLATE TO ES
           MOVE SPACES TO LINE-OUT
           MOVE 1 TO P
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 7
               MOVE KE(I) TO K
               READ F INVALID KEY MOVE "I" TO BRANCH
                   NOT INVALID KEY MOVE "V" TO BRANCH
               END-READ
               STRING FS BRANCH " " DELIMITED BY SIZE INTO LINE-OUT WITH POINTER P
           END-PERFORM
           DISPLAY "R " LINE-OUT(1:P - 2)
           MOVE "nc" TO K
           READ F INVALID KEY MOVE "I" TO BRANCH
               NOT INVALID KEY MOVE "V" TO BRANCH
           END-READ
           DISPLAY "R-ABSENT " FS BRANCH
           PERFORM WALK
           DISPLAY "N " LINE-OUT(1:P - 2)
           CLOSE F
           OPEN I-O F
           DISPLAY "O2 " FS
           SET LOCALE LC_COLLATE TO USER-DEFAULT
           OPEN INPUT F
           DISPLAY "O3 " FS
           PERFORM WALK
           DISPLAY "M " LINE-OUT(1:P - 2)
           CLOSE F
           GOBACK.
       WALK.
           MOVE "n " TO K
           START F KEY IS NOT LESS THAN K
           DISPLAY "S " FS
           MOVE SPACES TO LINE-OUT
           MOVE 1 TO P
           PERFORM 7 TIMES
               READ F NEXT
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 7 OR KE(J) = K
                   CONTINUE
               END-PERFORM
               STRING J " " DELIMITED BY SIZE INTO LINE-OUT WITH POINTER P
           END-PERFORM
           READ F NEXT AT END MOVE "A" TO BRANCH
               NOT AT END MOVE "N" TO BRANCH
           END-READ
           DISPLAY "E " FS BRANCH.
END PROGRAM PB3331LK.
*>--- test
*> id: file_collating_seq
*> rules: [GR-12.4.5.7.4-2, GR-12.4.5.12.4-1, GR-14.9.30.4-13, GR-14.9.41.4-16, GR-14.9.41.4-17]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:12.4.5.7 file-control COLLATING SEQUENCE clause (INDEXED record-key
      *> collating). The prime key collates under ALPHABET REV (Z..A), so the
      *> ascending key order is the REVERSE of native: records WRITTEN A, M, Z
      *> read back (READ NEXT) as Z, M, A (§2023:12.4.5.5.3 GR2c — ascending within a
      *> key of reference according to that key's collating sequence). A START
      *> KEY >= "M" under REV positions at M and walks M, A (weights: Z<M<A).
      *> Then an equivalence-class alphabet (EQV maps 'A' and 'B' to one weight)
      *> makes two byte-different keys EQUAL: the second WRITE of a weight-equal
      *> prime key is duplicate-key '22' (§2023:12.4.5.12.4 GR1 — equality per the
      *> collating sequence). Native ordinal ordering would print A,M,Z and admit
      *> both keys; this golden is greenfield-only (the legacy has no clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILECOLSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA"
           ALPHABET EQV IS "A" ALSO "B".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "file-collating-seq.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-FS
               COLLATING SEQUENCE IS REV.
           SELECT EQF ASSIGN TO "file-collating-eqv.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS EQ-KEY
               FILE STATUS IS WS-FS
               COLLATING SEQUENCE IS EQV.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(1).
          05 IX-DATA PIC X(9).
       FD EQF.
       01 EQ-REC.
          05 EQ-KEY  PIC X(1).
          05 EQ-DATA PIC X(9).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC 9 VALUE 0.
       01 WS-FS  PIC X(2) VALUE "00".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF.
           MOVE "A" TO IX-KEY. WRITE IX-REC.
           MOVE "M" TO IX-KEY. WRITE IX-REC.
           MOVE "Z" TO IX-KEY. WRITE IX-REC.
           CLOSE IXF.
           OPEN INPUT IXF.
           DISPLAY "READ-NEXT UNDER REV:".
           PERFORM UNTIL WS-EOF = 1
               READ IXF NEXT
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY "  K=" IX-KEY
               END-READ
           END-PERFORM.
           CLOSE IXF.
           OPEN INPUT IXF.
           MOVE "M" TO IX-KEY.
           START IXF KEY IS >= IX-KEY
               INVALID KEY DISPLAY "  START-INVALID"
               NOT INVALID KEY DISPLAY "START >= M UNDER REV:"
           END-START.
           MOVE 0 TO WS-EOF.
           PERFORM UNTIL WS-EOF = 1
               READ IXF NEXT
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY "  K=" IX-KEY
               END-READ
           END-PERFORM.
           CLOSE IXF.
           OPEN OUTPUT EQF.
           MOVE "A" TO EQ-KEY. WRITE EQ-REC.
           DISPLAY "WRITE A EQV FS=" WS-FS.
           MOVE "B" TO EQ-KEY. WRITE EQ-REC.
           DISPLAY "WRITE B EQV FS=" WS-FS.
           CLOSE EQF.
           GOBACK.
END PROGRAM FILECOLSEQ.
*>--- test
*> id: pb1074_file_collating_key_class
*> rules: [GR-12.4.5.7.4-2, GR-12.4.5.7.4-3, GR-12.4.5.7.4-5, GR-12.4.5.12.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1074 — the file-control COLLATING SEQUENCE applies BY THE KEY'S CLASS (ISO §2023:12.4.5.7.4):
      *> GR2 "An alphanumeric collating sequence referenced by alphabet-name-1 applies to any record keys of
      *> class alphanumeric", GR3 "A national collating sequence referenced by alphabet-name-2 applies to any
      *> record keys of class national", GR5 "If alphabet-name-2 is not specified ... the native national
      *> collating sequence applies to any record keys of class national". So an alphanumeric alphabet never
      *> reorders a national key, nor re-judges its uniqueness (§2023:12.4.5.12.4 GR1).
      *> File IXF: national prime key, alphanumeric alternate key, FOR ALPHANUMERIC IS REV and FOR NATIONAL IS
      *> NNAT (the NATIVE national sequence): the prime key walks A M Z, the alternate key Z M A.
      *> File G: national prime key under COLLATING SEQUENCE IS EQV ("A" ALSO "B" — alphanumeric): N"A" and N"B"
      *> are unequal in the native national sequence, so both WRITEs succeed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1074KC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA"
           ALPHABET EQV IS "A" ALSO "B"
           ALPHABET NNAT FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb1074kc.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT WITH DUPLICATES
               FILE STATUS IS WS-FS
               COLLATING SEQUENCE FOR ALPHANUMERIC IS REV
                                  FOR NATIONAL IS NNAT.
           SELECT G ASSIGN TO "pb1074kg.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS G-KEY
               FILE STATUS IS WS-FS
               COLLATING SEQUENCE IS EQV.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC N(1).
          05 IX-ALT  PIC X(1).
       FD G.
       01 G-REC.
          05 G-KEY   PIC N(1).
          05 G-DAT   PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC 9 VALUE 0.
       01 WS-FS  PIC X(2) VALUE "00".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF.
           MOVE N"M" TO IX-KEY MOVE "M" TO IX-ALT WRITE IX-REC.
           MOVE N"A" TO IX-KEY MOVE "A" TO IX-ALT WRITE IX-REC.
           MOVE N"Z" TO IX-KEY MOVE "Z" TO IX-ALT WRITE IX-REC.
           CLOSE IXF.
           OPEN INPUT IXF.
           DISPLAY "PRIME:" WITH NO ADVANCING.
           PERFORM UNTIL WS-EOF = 1 OR WS-FS NOT = "00"
               READ IXF NEXT
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY " " IX-ALT WITH NO ADVANCING
               END-READ
           END-PERFORM.
           DISPLAY " .".
           MOVE "Z" TO IX-ALT.
           START IXF KEY IS >= IX-ALT.
           MOVE 0 TO WS-EOF.
           DISPLAY "ALT:" WITH NO ADVANCING.
           PERFORM UNTIL WS-EOF = 1 OR WS-FS NOT = "00"
               READ IXF NEXT
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY " " IX-ALT WITH NO ADVANCING
               END-READ
           END-PERFORM.
           DISPLAY " .".
           CLOSE IXF.
           OPEN OUTPUT G.
           MOVE N"A" TO G-KEY MOVE "G1" TO G-DAT WRITE G-REC.
           DISPLAY "GW1 " WS-FS.
           MOVE N"B" TO G-KEY MOVE "G2" TO G-DAT WRITE G-REC.
           DISPLAY "GW2 " WS-FS.
           CLOSE G.
           GOBACK.
END PROGRAM PB1074KC.
*>--- test
*> id: pb1074-file-collating-alphabet-class
*> rules: [SR-12.4.5.7.3-1, SR-12.4.5.7.3-2, SR-12.4.5.7.3-7]
*> portable: unverified
*>---
      *> kb/Work PB1074 — ISO §2023:12.4.5.7.3 SR1 "Alphabet-name-1 shall reference an alphabet that defines an
      *> alphanumeric collating sequence", SR2 "Alphabet-name-2 shall reference an alphabet that defines a
      *> national collating sequence", SR7 "When the class of data-name-1 or record-key-name-1 is national,
      *> alphabet-name-3 shall reference an alphabet that defines a national collating sequence". They are rules
      *> about the clause AS WRITTEN: NOSUCH is refused although the key-level clause shadows it for every key,
      *> REV (alphanumeric) is refused as alphabet-name-2, and REV is refused on the national key IX-KEY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1074NG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb1074ng.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               COLLATING SEQUENCE IS NOSUCH REV
               COLLATING SEQUENCE OF IX-KEY IS REV.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC N(1).
          05 IX-DAT  PIC X(1).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF CLOSE IXF.
           STOP RUN.
*>--- test
*> id: l1-file-collating-key-subscripted
*> rules: [SR-12.4.5.7.3-6, FMT-12.4.5.7.2]
*> portable: unverified
*>---
      *> ISO §2023:12.4.5.7.3 SR6 — a Format-2 (key-level) COLLATING SEQUENCE
      *> operand shall not be subscripted.
      *>   cite.py --check 12.4.5.7.3 "Data-name-1 and record-key-name-1
      *>     shall not be subscripted." -> OK 6)
      *> 'COLLATING SEQUENCE OF IX-KEY (1) IS REV' writes a subscript on
      *> data-name-1. Everything else about the entry is legal: the file
      *> is INDEXED, IX-KEY is its declared RECORD KEY data-name (SR4)
      *> and REV is an alphanumeric alphabet (SR7), so the subscript is
      *> the only ground for rejection. The §2023:12.4.5.7.2 Format-2 operand
      *> is parsed as a data reference (a QUALIFIED data-name is legal,
      *> kb/Work PB1075), and the one data-name-n capture refuses the
      *> subscript by name: COBOL2024, which is what the .err holds
      *> (it was the parse error COBOL0312 while the grammar took a bare
      *> word).
      *> Reject-at names 2002 onward: the file-control COLLATING SEQUENCE
      *> clause is a COBOL-2002 introduction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1COLK06.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "l1colk06.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               COLLATING SEQUENCE OF IX-KEY (1) IS REV.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(1).
          05 IX-DATA PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF.
           CLOSE IXF.
           STOP RUN.
*>--- test
*> id: pb703-collating-key-in-two-clauses
*> rules: [SR-12.4.5.7.3-8]
*> portable: unverified
*>---
      *> ISO §2023:12.4.5.7.3 SR8 - "Neither data-name-1 nor record-key-name-1 shall be
      *> specified in more than one COLLATING SEQUENCE clause." IX-KEY is named by TWO
      *> key-level (Format-2) COLLATING SEQUENCE clauses of ONE file control entry, which
      *> is exactly "more than one COLLATING SEQUENCE clause" - the violation.
      *>
      *> This case is the DISCRIMINATOR for kb/Work PB703: the fix relaxed the CLAUSE
      *> boundary, not the rule. Its sibling positive golden
      *> conformance-suite/cases/12.4.5.7-COLLATING-SEQUENCE/pb703_collating_key_named_twice.cob names IX-KEY TWICE
      *> INSIDE ONE clause and must COMPILE, because §2023:12.4.5.7.2's Format-2 figure prints
      *> the ellipsis immediately right of the closing brace of
      *> { data-name-1 | record-key-name-1 } and §2023:5.2.7 makes the brace group the repeated
      *> portion - so one clause may list a name more than once, and one clause is never
      *> "more than one". Delete the boundary and this program compiles; delete the rule
      *> and this program compiles. Both directions are pinned.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB703TWO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA"
           ALPHABET DREV IS "9876543210".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb703-two-clauses.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT
               COLLATING SEQUENCE OF IX-KEY IS REV
               COLLATING SEQUENCE OF IX-ALT IX-KEY IS DREV.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(1).
          05 IX-ALT  PIC X(1).
          05 IX-DATA PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 1 TO WS-N.
           STOP RUN.
