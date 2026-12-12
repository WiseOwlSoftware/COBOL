*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1099_record_key_source
*> rules: [SR-12.4.5.6.3-6, GR-12.4.5.6.4-2, SR-12.4.5.12.3-5, GR-12.4.5.12.4-2, GR-12.4.5.12.4-4, SR-14.9.30.3-11, SR-14.9.30.3-12, SR-14.9.41.3-7, GR-14.9.41.4-13, GR-14.9.41.4-15, GR-14.9.41.4-16, GR-14.9.41.4-17, FMT-12.4.5.6.2, FMT-12.4.5.12.2, FMT-14.9.41.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1099 Q1 - the SOURCE phrase of the RECORD KEY and ALTERNATE RECORD KEY clauses at its
      *> provisional introducing edition COBOL-2002 (VCR row 7.36; constructs.json record-key-source-2002;
      *> below 2002 it is COBOL0900, negative pb1099-record-key-source-85). Annex A.3 item 40 makes the
      *> capability processor-dependent; this implementation provides it.
      *>   cite.py --check 12.4.5.12.4 "Record-key-name-1 defines a record key consisting of the
      *>     concatenation of all occurrences of data-name-2 in the order specified" -> OK 12.4.5.12.4 2)
      *>   cite.py --check 12.4.5.6.4 (the same sentence) -> OK 12.4.5.6.4 2)
      *>   cite.py --check 14.9.41.4 "or else the length of record-key-name-1, if specified" -> OK 17) b)
      *> The prime key IX-PK is IX-B then IX-A - the REVERSE of their order in the record - and the
      *> alternate key IX-AK is IX-D then IX-C, WITH DUPLICATES. The alternate clause omits the optional
      *> words KEY and IS (12.4.5.6.2: only ALTERNATE, RECORD and SOURCE are underlined).
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES:
      *>   W1 00 / W2 00   REC1 (key ZZ01, alt 2X) and REC2 (AA02, 1Y) are released.
      *>   W3 02           REC3 (MM01, alt 2X) duplicates REC1's alternate key, which WITH DUPLICATES
      *>                   permits (12.4.5.6.4 GR4); 9.1.13.2 item 2 c) reports it '02'.
      *>   W4 22           REC4 has IX-A = 01 like REC3 and IX-B = ZZ like REC1: its CONCATENATED prime
      *>                   key ZZ01 equals REC1's (12.4.5.12.4 GR1/GR2), so the WRITE is refused '22'.
      *>   N1 00 REC2 / N2 00 REC3 / N3 00 REC1 / N4 10   sequential READ by the prime key orders the
      *>                   records by the concatenation IX-B IX-A: AA02 < MM01 < ZZ01, then at end.
      *>   R1 00 REC1      READ KEY IS IX-AK with IX-D IX-C = 2X: of the two records whose alternate key
      *>                   is 2X, the first released (14.9.30.4 GR32).
      *>   R2 00 REC2      READ KEY IS IX-PK IN IXF (8.4.2.2.2 Format 6) with IX-B IX-A = AA02.
      *>   R3 23           READ KEY IS IX-PK with QQ01: no such key, invalid key.
      *>   S1 00           START KEY IS > IX-AK with IX-D IX-C = 1Y: the alternate key becomes the key of
      *>                   reference (14.9.41.4 GR16) and the first key > 1Y is 2X.
      *>   S2 02 REC1 / S3 00 REC3 / S4 10   READ NEXT on the alternate key: the duplicates in release
      *>                   order (14.9.30.4 GR26); the first is followed by a duplicate, so '02' (GR27).
      *>   L1 00 REC3 / L2 00 REC1   START KEY IS = IX-PK WITH LENGTH 2 with IX-B = MM: the first 2
      *>                   characters of the concatenation are IX-B (14.9.41.4 GR17 a)/b)), so REC3; READ
      *>                   NEXT continues on the prime key.
      *>   D1 00 / F1 00 REC3   DELETE with IX-B IX-A = AA02 removes REC2 (14.9.10.4 GR3); START with no
      *>                   KEY phrase (GR15: EQUAL on the prime record key) on MM01 finds REC3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1099RK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb1099rk.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-PK SOURCE IS IX-B IX-A
               ALTERNATE RECORD IX-AK SOURCE IX-D IX-C WITH DUPLICATES
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-A    PIC X(2).
          05 IX-DATA PIC X(4).
          05 IX-B    PIC X(2).
          05 IX-C    PIC X(1).
          05 IX-D    PIC X(1).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           MOVE "01REC1ZZX2" TO IX-REC
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           DISPLAY "W1 " FS
           MOVE "02REC2AAY1" TO IX-REC
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           DISPLAY "W2 " FS
           MOVE "01REC3MMX2" TO IX-REC
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           DISPLAY "W3 " FS
           MOVE "01REC4ZZQ9" TO IX-REC
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           DISPLAY "W4 " FS
           CLOSE IXF

           OPEN I-O IXF
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "N1 " FS " " IX-DATA
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "N2 " FS " " IX-DATA
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "N3 " FS " " IX-DATA
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "N4 " FS

           MOVE "2" TO IX-D
           MOVE "X" TO IX-C
           READ IXF KEY IS IX-AK INVALID KEY CONTINUE END-READ
           DISPLAY "R1 " FS " " IX-DATA
           MOVE "AA" TO IX-B
           MOVE "02" TO IX-A
           READ IXF KEY IS IX-PK IN IXF INVALID KEY CONTINUE END-READ
           DISPLAY "R2 " FS " " IX-DATA
           MOVE "QQ" TO IX-B
           MOVE "01" TO IX-A
           READ IXF KEY IS IX-PK INVALID KEY CONTINUE END-READ
           DISPLAY "R3 " FS

           MOVE "1" TO IX-D
           MOVE "Y" TO IX-C
           START IXF KEY IS > IX-AK INVALID KEY CONTINUE END-START
           DISPLAY "S1 " FS
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "S2 " FS " " IX-DATA
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "S3 " FS " " IX-DATA
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "S4 " FS

           MOVE "MM" TO IX-B
           MOVE "??" TO IX-A
           START IXF KEY IS = IX-PK WITH LENGTH 2
               INVALID KEY CONTINUE END-START
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "L1 " FS " " IX-DATA
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "L2 " FS " " IX-DATA

           MOVE "AA" TO IX-B
           MOVE "02" TO IX-A
           DELETE IXF INVALID KEY CONTINUE END-DELETE
           DISPLAY "D1 " FS
           MOVE "MM" TO IX-B
           MOVE "01" TO IX-A
           START IXF INVALID KEY CONTINUE END-START
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "F1 " FS " " IX-DATA
           CLOSE IXF
           GOBACK.
END PROGRAM PB1099RK.
*>--- test
*> id: pb1072-suppress-when-sr7
*> rules: [SR-12.4.5.6.3-7]
*> portable: unverified
*>---
      *> kb/Work PB1072 — ISO §2023:12.4.5.6.3 SR7: "Literal-1 shall be an alphanumeric literal, a national literal,
      *> or a figurative constant, and shall be of the same category as data-name-1 or data-name-2. If ALL
      *> literal is specified, the literal shall be one character long." All three obligations are broken
      *> below (a numeric literal, a national literal on an alphanumeric key, an ALL literal two characters
      *> long); each compiled clean before the screen existed. (Below 2023 the SUPPRESS phrase itself is
      *> refused by its introduction gate.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1072NG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1072ng.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-A1 SUPPRESS WHEN 5
               ALTERNATE RECORD KEY IS R-A2 SUPPRESS WHEN N"A"
               ALTERNATE RECORD KEY IS R-A3 SUPPRESS WHEN ALL "AB".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-A1  PIC X(3).
          05 R-A2  PIC X(3).
          05 R-A3  PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F CLOSE F.
           STOP RUN.
*>--- test
*> id: pb1072_suppress_when_forms
*> rules: [SR-12.4.5.6.3-7, GR-12.4.5.6.4-6, GR-14.9.35.4-24, GR-14.9.35.4-25, GR-14.9.51.4-35, GR-14.9.51.4-41]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1072 — the SUPPRESS WHEN literal-1 is the key suppression value in EVERY form ISO §2023:12.4.5.6.3
      *> SR7 admits: "Literal-1 shall be an alphanumeric literal, a national literal, or a figurative constant".
      *> §2023:12.4.5.6.4 GR6: no alternate access path to a record "when the value of data-name-1 ... in that record
      *> is equal to literal-1"; GR4 makes that equality a relation condition, so a figurative / ALL literal is
      *> repeated to the key's size (§2023:8.3.3.6.4 GR2) and a shorter literal space-extended (§2023:8.8.4.2.7 GR2).
      *> A constant-name (§2023:13.10.3 SR2) and a symbolic-character (§2023:8.3.3.6.2 Format 7) stand for literal-1.
      *> §2023:14.9.51.4 GR41: suppressed entries never cause a duplicate key condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1072SW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS STAR IS 43.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1072sw.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-SP SUPPRESS WHEN SPACES
               ALTERNATE RECORD KEY IS R-NA SUPPRESS WHEN SPACE
               ALTERNATE RECORD KEY IS R-SH WITH DUPLICATES
                   SUPPRESS WHEN "X"
               ALTERNATE RECORD KEY IS R-AL WITH DUPLICATES
                   SUPPRESS WHEN ALL "*"
               ALTERNATE RECORD KEY IS R-NL WITH DUPLICATES
                   SUPPRESS WHEN N"Q"
               ALTERNATE RECORD KEY IS R-CN WITH DUPLICATES
                   SUPPRESS WHEN K-NONE
               ALTERNATE RECORD KEY IS R-SY WITH DUPLICATES
                   SUPPRESS WHEN STAR
               ALTERNATE RECORD KEY IS R-CC WITH DUPLICATES
                   SUPPRESS WHEN "A" & "B"
               ALTERNATE RECORD KEY IS R-HV WITH DUPLICATES
                   SUPPRESS WHEN HIGH-VALUES
               ALTERNATE RECORD KEY IS R-LT WITH DUPLICATES
                   SUPPRESS WHEN "AB   "
               ALTERNATE RECORD KEY IS R-LX WITH DUPLICATES
                   SUPPRESS WHEN "ABC"
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-SP  PIC X(3).
          05 R-NA  PIC X(5).
          05 R-SH  PIC X(3).
          05 R-AL  PIC X(3).
          05 R-NL  PIC N(2).
          05 R-CN  PIC X(4).
          05 R-SY  PIC X(2).
          05 R-CC  PIC X(2).
          05 R-HV  PIC X(2).
          05 R-LT  PIC X(2).
          05 R-LX  PIC X(2).
       WORKING-STORAGE SECTION.
       01 K-NONE CONSTANT AS "NONE".
       01 WS-FS  PIC X(2).
       01 EOF    PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
      *>   Record 01: every suppressible key holds its suppression value; R-NA holds the WORD "SPACE".
           MOVE "01" TO R-KEY MOVE SPACES TO R-SP MOVE "SPACE" TO R-NA
           MOVE "X" TO R-SH MOVE ALL "*" TO R-AL MOVE N"Q" TO R-NL
           MOVE "NONE" TO R-CN MOVE ALL STAR TO R-SY MOVE "AB" TO R-CC
           MOVE HIGH-VALUES TO R-HV MOVE "AB" TO R-LT MOVE "AB" TO R-LX
           WRITE R DISPLAY "W1 " WS-FS.
      *>   Record 02: R-SP spaces again (suppressed: no duplicate), R-NA the word "SPACE" again (NOT the
      *>   suppression value, so a duplicate -> '22').
           MOVE "02" TO R-KEY MOVE SPACES TO R-SP
           WRITE R DISPLAY "W2 " WS-FS.
      *>   Record 03: same as 01 but R-NA spaces (suppressed), R-SH "Z" (not suppressed), and R-LX "AB" again
      *>   (a duplicate on a WITH DUPLICATES key that "ABC" never suppresses -> '02').
           MOVE "03" TO R-KEY MOVE SPACES TO R-NA MOVE "Z" TO R-SH
           WRITE R DISPLAY "W3 " WS-FS.
      *>   Record 04: nothing suppressed.
           MOVE "04" TO R-KEY MOVE "ABC" TO R-SP MOVE "OTHER" TO R-NA
           MOVE "Y" TO R-SH MOVE "**A" TO R-AL MOVE N"QQ" TO R-NL
           MOVE "SOME" TO R-CN MOVE "+-" TO R-SY MOVE "AC" TO R-CC
           MOVE "ZZ" TO R-HV MOVE "AC" TO R-LT MOVE "AC" TO R-LX
           WRITE R DISPLAY "W4 " WS-FS.
           CLOSE F.
           OPEN I-O F.
      *>   REWRITE 03 so R-NA LEAVES suppression (spaces -> the word "OTHR1") and R-SH ENTERS it.
           MOVE "03" TO R-KEY READ F
           MOVE "OTHR1" TO R-NA MOVE "X" TO R-SH
           REWRITE R DISPLAY "RW3 " WS-FS.
      *>   REWRITE 04 so R-NA becomes the WORD "SPACE", which record 01 holds: not the suppression value, so
      *>   §2023:14.9.35.4 GR25c '22' and the record is left unchanged.
           MOVE "04" TO R-KEY READ F
           MOVE "SPACE" TO R-NA
           REWRITE R DISPLAY "RW4 " WS-FS.
           MOVE "OTHR1" TO R-NA
           READ F KEY IS R-NA INVALID KEY DISPLAY "RNA INVALID " WS-FS
             NOT INVALID KEY DISPLAY "RNA FOUND " R-KEY END-READ.
      *>   Each alternate key walked from its lowest value: only unsuppressed records are delivered.
           MOVE LOW-VALUES TO R-SP START F KEY >= R-SP
           DISPLAY "SP:" WITH NO ADVANCING PERFORM WALK.
           MOVE LOW-VALUES TO R-NA START F KEY >= R-NA
           DISPLAY "NA:" WITH NO ADVANCING PERFORM WALK.
           MOVE LOW-VALUES TO R-SH START F KEY >= R-SH
           DISPLAY "SH:" WITH NO ADVANCING PERFORM WALK.
           MOVE LOW-VALUES TO R-AL START F KEY >= R-AL
           DISPLAY "AL:" WITH NO ADVANCING PERFORM WALK.
           MOVE LOW-VALUES TO R-NL START F KEY >= R-NL
           DISPLAY "NL:" WITH NO ADVANCING PERFORM WALK.
           MOVE LOW-VALUES TO R-CN START F KEY >= R-CN
           DISPLAY "CN:" WITH NO ADVANCING PERFORM WALK.
           MOVE LOW-VALUES TO R-SY START F KEY >= R-SY
           DISPLAY "SY:" WITH NO ADVANCING PERFORM WALK.
           MOVE LOW-VALUES TO R-CC START F KEY >= R-CC
           DISPLAY "CC:" WITH NO ADVANCING PERFORM WALK.
           MOVE LOW-VALUES TO R-HV START F KEY >= R-HV
           DISPLAY "HV:" WITH NO ADVANCING PERFORM WALK.
           MOVE LOW-VALUES TO R-LT START F KEY >= R-LT
           DISPLAY "LT:" WITH NO ADVANCING PERFORM WALK.
           MOVE LOW-VALUES TO R-LX START F KEY >= R-LX
           DISPLAY "LX:" WITH NO ADVANCING PERFORM WALK.
      *>   A random READ by the suppression value itself finds nothing (GR6 NOTE — "as if they did not exist").
           MOVE SPACES TO R-SP
           READ F KEY IS R-SP INVALID KEY DISPLAY "RSP " WS-FS
             NOT INVALID KEY DISPLAY "RSP FOUND " R-KEY END-READ.
           MOVE N"Q" TO R-NL
           READ F KEY IS R-NL INVALID KEY DISPLAY "RNL " WS-FS
             NOT INVALID KEY DISPLAY "RNL FOUND " R-KEY END-READ.
           CLOSE F.
           GOBACK.
       WALK.
           MOVE 0 TO EOF.
           PERFORM UNTIL EOF = 1
             READ F NEXT AT END MOVE 1 TO EOF
               NOT AT END DISPLAY " " R-KEY WITH NO ADVANCING
             END-READ
           END-PERFORM.
           DISPLAY " .".
END PROGRAM PB1072SW.
