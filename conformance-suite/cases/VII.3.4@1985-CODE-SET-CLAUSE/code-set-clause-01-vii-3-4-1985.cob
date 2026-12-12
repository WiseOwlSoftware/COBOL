      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VII_3_4_2
      *> rules: [1985-FMT-VII.3.4.2]
      *> accept: [85]
      *>---
      *> §1985:VII.3.4.2 (THE CODE-SET CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CSET1.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     ALPHABET ASC IS STANDARD-1.
000700 INPUT-OUTPUT SECTION.
000800 FILE-CONTROL.
000900     SELECT F1 ASSIGN TO DISK1
001000         ORGANIZATION IS SEQUENTIAL.
001100 DATA DIVISION.
001200 FILE SECTION.
001300 FD  F1
001400     LABEL RECORDS ARE STANDARD
001500     CODE-SET IS ASC.
001600 01  F1-REC PIC X(5).
001700 PROCEDURE DIVISION.
001800 P1.
001900     OPEN OUTPUT F1.
002000     MOVE "HELLO" TO F1-REC.
002100     WRITE F1-REC.
002200     CLOSE F1.
002300     OPEN INPUT F1.
002400     READ F1 AT END DISPLAY "EOF".
002500     DISPLAY F1-REC.
002600     CLOSE F1.
002700     EXIT PROGRAM.
       END PROGRAM CSET1.
      *>--- test
      *> id: 1985-GR-VII_3_4_4-1
      *> rules: [1985-GR-VII.3.4.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.3.4.4 GR1 (THE CODE-SET CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASCII-SET IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CS-FILE ASSIGN TO CSDATA
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  CS-FILE
           CODE-SET IS ASCII-SET.
       01  CS-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT CS-FILE.
           MOVE "HELLO" TO CS-REC.
           WRITE CS-REC.
           CLOSE CS-FILE.
           OPEN INPUT CS-FILE.
           READ CS-FILE AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N" DISPLAY CS-REC.
           CLOSE CS-FILE.
           EXIT PROGRAM.
       END PROGRAM CSTEST.
      *>--- test
      *> id: g85_bf03_05
      *> rules: [1985-GR-VII.3.4.4-1, 1985-GR-VII.3.4.4-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> §1985:VII.3.4.4 GR1 - with CODE-SET, the character set on the
      *> external media is alphabet-name-1's (a) and the clause is the
      *> conversion to and from native on each input and output (b).
      *> §1985:VII.3.4.4 GR2 - without CODE-SET the native character set
      *> is assumed on the media. FE (CODE-SET EBCDIC, an implementor-
      *> name-2 alphabet, §1985:VI.4.5.4 GR4c) and FR (no CODE-SET)
      *> share one physical file. FE writes "AB012": FE reads it back
      *> unchanged (GR1b), FR reads the EBCDIC codes C1 C2 F0 F1 F2 as
      *> the native characters of those codes (GR1a, GR2: ORD under the
      *> native sequence is code + 1). FR then writes and reads "AB012"
      *> unchanged (GR2). Skipping the conversion prints 66 67 49 50 51.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0305.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-EBC IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FE ASSIGN TO "g85bf0305.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FR ASSIGN TO "g85bf0305.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FE
           CODE-SET IS A-EBC.
       01  RE PIC X(5).
       FD  FR.
       01  RR PIC X(5).
       WORKING-STORAGE SECTION.
       01  I  PIC 9.
       01  N3 PIC 999.
       01  I-E PIC X.
       01  N3-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT FE.
           MOVE "AB012" TO RE.
           WRITE RE.
           CLOSE FE.
           OPEN INPUT FE.
           MOVE SPACES TO RE.
           READ FE AT END DISPLAY "FE-EOF".
           DISPLAY "FE-READ=[" RE "]".
           CLOSE FE.
           OPEN INPUT FR.
           MOVE SPACES TO RR.
           READ FR AT END DISPLAY "FR-EOF".
           CLOSE FR.
           PERFORM P2 VARYING I FROM 1 BY 1 UNTIL I > 5.
           OPEN OUTPUT FR.
           MOVE "AB012" TO RR.
           WRITE RR.
           CLOSE FR.
           OPEN INPUT FR.
           MOVE SPACES TO RR.
           READ FR AT END DISPLAY "FR-EOF".
           DISPLAY "FR-READ=[" RR "]".
           CLOSE FR.
           EXIT PROGRAM.
       P2.
           COMPUTE N3 = FUNCTION ORD(RR(I:1)).
           MOVE I TO I-E
           MOVE N3 TO N3-E
           DISPLAY "MEDIUM-" I-E "=" N3-E.
       END PROGRAM G85BF0305.
      *>--- test
      *> id: 1985-GR-VII_3_4_4-3
      *> rules: [1985-GR-VII.3.4.4-3]
      *> accept: [85]
      *>---
      *> §1985:VII.3.4.4 GR3 (THE CODE-SET CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "EXTFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL
           CODE-SET IS STD1.
       01  EXT-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-FILE.
           CALL "CSWRITE".
           CLOSE EXT-FILE.
           OPEN INPUT EXT-FILE.
           READ EXT-FILE AT END DISPLAY "EOF".
           DISPLAY EXT-REC.
           CLOSE EXT-FILE.
           EXIT PROGRAM.
       END PROGRAM CSMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSWRITE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASCII-CODE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "EXTFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL
           CODE-SET IS ASCII-CODE.
       01  EXT-REC PIC X(5).
       PROCEDURE DIVISION.
       WRITE-PARA.
           MOVE "HELLO" TO EXT-REC.
           WRITE EXT-REC.
           EXIT PROGRAM.
       END PROGRAM CSWRITE.
      *>--- test
      *> id: pb5300-external-code-set-differs
      *> rules: [1985-GR-VII.3.4.4-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5300. §1985:VII.3.4.4 GR3: "all CODE-SET clauses in the run
      *> unit which are associated with that file connector must have the
      *> same character set". STANDARD-1 against the native set: refused
      *> (COBOL6847).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5300X5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1
           ALPHABET AL2 IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5300x5.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           CODE-SET IS AL1.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT SF
           MOVE "ABCD" TO SF-REC
           WRITE SF-REC
           CLOSE SF
           OPEN INPUT SF
           CALL "P5300X5S"
           CLOSE SF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MP5300X5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5300X5S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1
           ALPHABET AL2 IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5300x5.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           CODE-SET IS AL2.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           READ SF AT END DISPLAY "EOF"
               NOT AT END DISPLAY "READ " SF-REC
           END-READ
           EXIT PROGRAM.
       END PROGRAM P5300X5S.
      *>--- test
      *> id: 1985-SR-VII_3_4_3-1
      *> rules: [1985-SR-VII.3.4.3-1]
      *> portable: unverified
      *>---
      *> §1985:VII.3.4.3 SR1 (THE CODE-SET CLAUSE). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1672 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "OUTFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE
           LABEL RECORDS ARE STANDARD
           CODE-SET IS ASC.
       01  OUT-REC.
           05  OUT-NAME PIC X(10).
           05  OUT-AMT  PIC S9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5202-report-code-set-sign-separate
      *> rules: [1985-SR-VII.3.4.3-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5202 - the accepted twin of
      *> pb5202-report-code-set-signed-item-refused: with SIGN IS LEADING
      *> SEPARATE written on the signed printable item (§1985:VII.3.4.3
      *> SR1, cite.py OK) the report file's CODE-SET clause is satisfied, an
      *> unsigned numeric item and an alphanumeric item need no clause, and
      *> the program runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5202RPTSEP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5202RPTSEP.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           CODE-SET IS ASC
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC S9(4) VALUE -12.
       01  WS-CNT PIC 9(4) VALUE 7.
       REPORT SECTION.
       RD  R1.
       01  DETAIL-LINE TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN 1 PIC X(4) VALUE "AMT ".
               10  COLUMN 6 PIC S9(4) SIGN IS LEADING SEPARATE
                   SOURCE IS WS-AMT.
               10  COLUMN 12 PIC 9(4) SOURCE IS WS-CNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE R1.
           GENERATE DETAIL-LINE.
           TERMINATE R1.
           CLOSE RPT-FILE.
           DISPLAY "OK".
           EXIT PROGRAM.
       END PROGRAM PB5202RPTSEP.
      *>--- test
      *> id: pb5202-report-code-set-signed-item-refused
      *> rules: [1985-SR-VII.3.4.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5202 - §1985:VII.3.4.3 SR1: "If the CODE-SET clause is
      *> specified for a file, all data in that file must be described as
      *> USAGE IS DISPLAY and any signed numeric data must be described
      *> with the SIGN IS SEPARATE clause." (cite.py OK). A report file
      *> takes the clause from the Sequential I-O module (§1985:XIII.3.2.4
      *> GR3), so the signed printable item PIC S9(4) (no SIGN clause) is
      *> refused at 85 with COBOL1672, as the same item in a record
      *> description entry of a sequential file is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5202RPTCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5202RPTCS.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           CODE-SET IS ASC
           REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC S9(4) VALUE -12.
       REPORT SECTION.
       RD  R1.
       01  DETAIL-LINE TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN 1 PIC X(4) VALUE "AMT ".
               10  COLUMN 6 PIC S9(4) SOURCE IS WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE R1.
           GENERATE DETAIL-LINE.
           TERMINATE R1.
           CLOSE RPT-FILE.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VII_3_4_3-2
      *> rules: [1985-SR-VII.3.4.3-2]
      *> portable: unverified
      *>---
      *> §1985:VII.3.4.3 SR2 (THE CODE-SET CLAUSE). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1672 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CSETT.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     ALPHABET A1 IS "A" THRU "Z".
000700 INPUT-OUTPUT SECTION.
000800 FILE-CONTROL.
000900     SELECT F1 ASSIGN TO OUTFILE.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  F1
001300     LABEL RECORDS ARE STANDARD
001400     CODE-SET IS A1.
001500 01  R1 PIC X(10).
001600 PROCEDURE DIVISION.
001700 P1.
001800     OPEN OUTPUT F1.
001900     CLOSE F1.
002000     STOP RUN.
