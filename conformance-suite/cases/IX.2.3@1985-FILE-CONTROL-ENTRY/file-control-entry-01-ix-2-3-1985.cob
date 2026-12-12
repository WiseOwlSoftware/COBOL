      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IX_2_3_2
      *> rules: [1985-FMT-IX.2.3.2]
      *> portable: unverified
      *>---
      *> §1985:IX.2.3.2 (THE FILE CONTROL ENTRY). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL5701 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000010 IDENTIFICATION DIVISION.
000020 PROGRAM-ID. IXFC.
000030 ENVIRONMENT DIVISION.
000040 INPUT-OUTPUT SECTION.
000050 FILE-CONTROL.
000060     SELECT IX-FILE ASSIGN TO "IXFILE" INDEXED.
000070 DATA DIVISION.
000080 FILE SECTION.
000090 FD  IX-FILE LABEL RECORDS ARE STANDARD.
000100 01  IX-REC.
000110     05 IX-KEY  PIC X(8).
000120     05 IX-DATA PIC X(20).
000130 PROCEDURE DIVISION.
000140 MAIN-PARA.
000150     DISPLAY "OK".
000160     STOP RUN.
      *>--- test
      *> id: pb5565-padding-on-indexed-85
      *> rules: [1985-FMT-IX.2.3.2]
      *>---
      *> kb/Work PB5565. §1985:IX.2.3.2 prints the indexed file control
      *> entry with no PADDING CHARACTER clause; the clause "specifies
      *> the character which is to be used for block padding on
      *> sequential files" (§1985:VII.2.7.4 GR1), so it belongs to the
      *> sequential entry alone. WiseOwl refuses the clause below at
      *> 85 with COBOL2912; a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5565IXP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5565IX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK
               PADDING CHARACTER IS "*".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05 FK PIC XX.
           05 FA PIC XX.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-IX_2_3_4-1
      *> rules: [1985-GR-IX.2.3.4-1]
      *> accept: [85]
      *>---
      *> §1985:IX.2.3.4 GR1 (THE FILE CONTROL ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL IXF ASSIGN TO "IXFDATA"
               RESERVE 2 AREAS
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IXF-KEY
               ALTERNATE RECORD KEY IS IXF-ALT WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF IS EXTERNAL.
       01  IXF-REC.
           05 IXF-KEY  PIC X(4).
           05 IXF-ALT  PIC X(2).
           05 IXF-DATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF.
           MOVE "K001" TO IXF-KEY.
           MOVE "A1" TO IXF-ALT.
           MOVE "ALPHA" TO IXF-DATA.
           WRITE IXF-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IXF.
           OPEN INPUT IXF.
           CALL "SUBPGM".
           CLOSE IXF.
           DISPLAY "MAIN DONE".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL IXF ASSIGN TO "IXFDATA"
               RESERVE 2 AREAS
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IXF-KEY
               ALTERNATE RECORD KEY IS IXF-ALT WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF IS EXTERNAL.
       01  IXF-REC.
           05 IXF-KEY  PIC X(4).
           05 IXF-ALT  PIC X(2).
           05 IXF-DATA PIC X(5).
       PROCEDURE DIVISION.
       SUB-PARA.
           MOVE "K001" TO IXF-KEY.
           READ IXF RECORD INVALID KEY DISPLAY "READ FAILED".
           DISPLAY IXF-DATA.
           MOVE "A1" TO IXF-ALT.
           READ IXF RECORD KEY IS IXF-ALT
               INVALID KEY DISPLAY "ALT READ FAILED".
           DISPLAY IXF-KEY.
           EXIT PROGRAM.
       END PROGRAM SUBPGM.
       END PROGRAM MAINPGM.
      *>--- test
      *> id: pb5567-external-alternate-keys-duplicates-differ
      *> rules: [1985-GR-IX.2.3.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5567. The second entry gives IXF-ALT2 a DUPLICATES phrase the first lacks:
      *> not the same DUPLICATES phrase (§1985:IX.2.3.4 GR1), COBOL6847.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5567BMAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB5567DATA"
           ORGANIZATION IS INDEXED
           ACCESS MODE IS DYNAMIC
           RECORD KEY IS IXF-KEY
           ALTERNATE RECORD KEY IS IXF-ALT WITH DUPLICATES
           ALTERNATE RECORD KEY IS IXF-ALT2.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF IS EXTERNAL.
       01  IXF-REC.
           05 IXF-KEY  PIC X(4).
           05 IXF-ALT  PIC X(2).
           05 IXF-ALT2 PIC X(2).
           05 IXF-DATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF.
           MOVE "K001" TO IXF-KEY. MOVE "A1" TO IXF-ALT.
           MOVE "B1" TO IXF-ALT2. MOVE "ALPHA" TO IXF-DATA.
           WRITE IXF-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IXF.
           OPEN INPUT IXF.
           CALL "PB5567BSUB".
           CLOSE IXF.
           DISPLAY "MAIN DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5567BSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB5567DATA"
           ORGANIZATION IS INDEXED
           ACCESS MODE IS DYNAMIC
           RECORD KEY IS IXF-KEY
           ALTERNATE RECORD KEY IS IXF-ALT2 WITH DUPLICATES
           ALTERNATE RECORD KEY IS IXF-ALT WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF IS EXTERNAL.
       01  IXF-REC.
           05 IXF-KEY  PIC X(4).
           05 IXF-ALT  PIC X(2).
           05 IXF-ALT2 PIC X(2).
           05 IXF-DATA PIC X(5).
       PROCEDURE DIVISION.
       SUB-PARA.
           MOVE "K001" TO IXF-KEY.
           READ IXF RECORD INVALID KEY DISPLAY "READ FAILED".
           DISPLAY IXF-DATA.
           EXIT PROGRAM.
       END PROGRAM PB5567BSUB.
       END PROGRAM PB5567BMAIN.
      *>--- test
      *> id: pb5567-external-alternate-keys-in-another-order
      *> rules: [1985-GR-IX.2.3.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5567. Two entries of one external file that name the same alternate keys
      *> with the same DUPLICATES phrases agree (§1985:IX.2.3.4 GR1: "the same number of
      *> alternate record keys, and the same DUPLICATES phrase") whatever order
      *> the clauses are written in (§1985:IX.2.3.3 SR1: any order). The key of reference a
      *> READ ... KEY or START ... KEY names is the key itself, never its place among the
      *> clauses of the entry that executes the verb, so the reordered describer reads and
      *> positions by each alternate key and finds the record that key names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5567AMAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB5567DATA"
           ORGANIZATION IS INDEXED
           ACCESS MODE IS DYNAMIC
           RECORD KEY IS IXF-KEY
           ALTERNATE RECORD KEY IS IXF-ALT WITH DUPLICATES
           ALTERNATE RECORD KEY IS IXF-ALT2.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF IS EXTERNAL.
       01  IXF-REC.
           05 IXF-KEY  PIC X(4).
           05 IXF-ALT  PIC X(2).
           05 IXF-ALT2 PIC X(2).
           05 IXF-DATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF.
           MOVE "K001" TO IXF-KEY. MOVE "A1" TO IXF-ALT.
           MOVE "B2" TO IXF-ALT2. MOVE "ALPHA" TO IXF-DATA.
           WRITE IXF-REC INVALID KEY DISPLAY "WRITE FAILED".
           MOVE "K002" TO IXF-KEY. MOVE "A2" TO IXF-ALT.
           MOVE "B1" TO IXF-ALT2. MOVE "GAMMA" TO IXF-DATA.
           WRITE IXF-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IXF.
           OPEN INPUT IXF.
           CALL "PB5567ASUB".
           CLOSE IXF.
           DISPLAY "MAIN DONE".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5567ASUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB5567DATA"
           ORGANIZATION IS INDEXED
           ACCESS MODE IS DYNAMIC
           RECORD KEY IS IXF-KEY
           ALTERNATE RECORD KEY IS IXF-ALT2
           ALTERNATE RECORD KEY IS IXF-ALT WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF IS EXTERNAL.
       01  IXF-REC.
           05 IXF-KEY  PIC X(4).
           05 IXF-ALT  PIC X(2).
           05 IXF-ALT2 PIC X(2).
           05 IXF-DATA PIC X(5).
       PROCEDURE DIVISION.
       SUB-PARA.
           MOVE "K001" TO IXF-KEY.
           READ IXF RECORD INVALID KEY DISPLAY "READ FAILED".
           DISPLAY IXF-DATA.
           MOVE SPACES TO IXF-REC.
           MOVE "B1" TO IXF-ALT2.
           READ IXF KEY IS IXF-ALT2 INVALID KEY DISPLAY "RD ALT2 FAIL".
           DISPLAY IXF-DATA.
           MOVE SPACES TO IXF-REC.
           MOVE "A1" TO IXF-ALT.
           READ IXF KEY IS IXF-ALT INVALID KEY DISPLAY "RD ALT FAIL".
           DISPLAY IXF-DATA.
           MOVE SPACES TO IXF-REC.
           MOVE "B2" TO IXF-ALT2.
           START IXF KEY IS = IXF-ALT2 INVALID KEY DISPLAY "ST FAIL".
           READ IXF NEXT RECORD AT END DISPLAY "NX FAIL".
           DISPLAY IXF-DATA.
           EXIT PROGRAM.
       END PROGRAM PB5567ASUB.
       END PROGRAM PB5567AMAIN.
      *>--- test
      *> id: pb5567-external-and-plain-describers-share-a-key-table
      *> rules: [1985-GR-IX.2.3.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5567. The alternate keys of a physical indexed file are the file's, not the
      *> entry's: an entry that is EXTERNAL and one that is not describe one file when they
      *> list the same alternate keys with the same DUPLICATES phrases (§1985:IX.2.3.4 GR1), in
      *> either order (§1985:IX.2.3.3 SR1). The plain entry creates one file and the external
      *> entry, whose clauses are in the other order, reads it by each alternate key; the
      *> external entry creates a second and the plain entry reads it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5567BMAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PLF ASSIGN TO "PB5567XDATA"
           ORGANIZATION IS INDEXED
           ACCESS MODE IS DYNAMIC
           RECORD KEY IS PLF-KEY
           ALTERNATE RECORD KEY IS PLF-ALT WITH DUPLICATES
           ALTERNATE RECORD KEY IS PLF-ALT2
           FILE STATUS IS PLF-ST.
           SELECT QLF ASSIGN TO "PB5567YDATA"
           ORGANIZATION IS INDEXED
           ACCESS MODE IS DYNAMIC
           RECORD KEY IS QLF-KEY
           ALTERNATE RECORD KEY IS QLF-ALT WITH DUPLICATES
           ALTERNATE RECORD KEY IS QLF-ALT2
           FILE STATUS IS QLF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  PLF.
       01  PLF-REC.
           05 PLF-KEY  PIC X(4).
           05 PLF-ALT  PIC X(2).
           05 PLF-ALT2 PIC X(2).
           05 PLF-DATA PIC X(5).
       FD  QLF.
       01  QLF-REC.
           05 QLF-KEY  PIC X(4).
           05 QLF-ALT  PIC X(2).
           05 QLF-ALT2 PIC X(2).
           05 QLF-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  PLF-ST PIC XX.
       01  QLF-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PLF.
           DISPLAY "PLF OPEN " PLF-ST.
           MOVE "K001" TO PLF-KEY. MOVE "A1" TO PLF-ALT.
           MOVE "B2" TO PLF-ALT2. MOVE "ALPHA" TO PLF-DATA.
           WRITE PLF-REC INVALID KEY DISPLAY "WRITE FAILED".
           MOVE "K002" TO PLF-KEY. MOVE "A2" TO PLF-ALT.
           MOVE "B1" TO PLF-ALT2. MOVE "GAMMA" TO PLF-DATA.
           WRITE PLF-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE PLF.
           CALL "PB5567BSUB".
           OPEN INPUT QLF.
           DISPLAY "QLF OPEN " QLF-ST.
           MOVE "B1" TO QLF-ALT2.
           READ QLF KEY IS QLF-ALT2 INVALID KEY DISPLAY "RD ALT2 FAIL".
           DISPLAY QLF-DATA.
           MOVE "A1" TO QLF-ALT.
           READ QLF KEY IS QLF-ALT INVALID KEY DISPLAY "RD ALT FAIL".
           DISPLAY QLF-DATA.
           CLOSE QLF.
           DISPLAY "MAIN DONE".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5567BSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "PB5567XDATA"
           ORGANIZATION IS INDEXED
           ACCESS MODE IS DYNAMIC
           RECORD KEY IS EF-KEY
           ALTERNATE RECORD KEY IS EF-ALT2
           ALTERNATE RECORD KEY IS EF-ALT WITH DUPLICATES
           FILE STATUS IS EF-ST.
           SELECT GF ASSIGN TO "PB5567YDATA"
           ORGANIZATION IS INDEXED
           ACCESS MODE IS DYNAMIC
           RECORD KEY IS GF-KEY
           ALTERNATE RECORD KEY IS GF-ALT2
           ALTERNATE RECORD KEY IS GF-ALT WITH DUPLICATES
           FILE STATUS IS GF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  EF IS EXTERNAL.
       01  EF-REC.
           05 EF-KEY  PIC X(4).
           05 EF-ALT  PIC X(2).
           05 EF-ALT2 PIC X(2).
           05 EF-DATA PIC X(5).
       FD  GF IS EXTERNAL.
       01  GF-REC.
           05 GF-KEY  PIC X(4).
           05 GF-ALT  PIC X(2).
           05 GF-ALT2 PIC X(2).
           05 GF-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  EF-ST PIC XX.
       01  GF-ST PIC XX.
       PROCEDURE DIVISION.
       SUB-PARA.
           OPEN INPUT EF.
           DISPLAY "EF OPEN " EF-ST.
           MOVE "B1" TO EF-ALT2.
           READ EF KEY IS EF-ALT2 INVALID KEY DISPLAY "RD ALT2 FAIL".
           DISPLAY EF-DATA.
           MOVE "A1" TO EF-ALT.
           READ EF KEY IS EF-ALT INVALID KEY DISPLAY "RD ALT FAIL".
           DISPLAY EF-DATA.
           CLOSE EF.
           OPEN OUTPUT GF.
           DISPLAY "GF OPEN " GF-ST.
           MOVE "K001" TO GF-KEY. MOVE "A1" TO GF-ALT.
           MOVE "B2" TO GF-ALT2. MOVE "DELTA" TO GF-DATA.
           WRITE GF-REC INVALID KEY DISPLAY "WRITE FAILED".
           MOVE "K002" TO GF-KEY. MOVE "A2" TO GF-ALT.
           MOVE "B1" TO GF-ALT2. MOVE "OMEGA" TO GF-DATA.
           WRITE GF-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE GF.
           EXIT PROGRAM.
       END PROGRAM PB5567BSUB.
       END PROGRAM PB5567BMAIN.
      *>--- test
      *> id: g85_bf03_07
      *> rules: [1985-GR-IX.2.3.4-2]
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
      *> §1985:IX.2.3.4 GR2 - the native character set is assumed for
      *> data on the external media of a indexed file (it has no
      *> CODE-SET clause). Each character written therefore reaches the
      *> medium and returns unconverted: D1 holds "Az9", a space,
      *> LOW-VALUE (native ordinal 1), HIGH-VALUE (native ordinal
      *> 65536) and the character of native ordinal 234 (SYMBOLIC
      *> CHARACTERS, §1985:VI.4.5.4 GR8). Each is read back
      *> and its ORD (native sequence, §1985:VI.4.4.4 GR6) printed;
      *> any conversion on the way out or back changes an ordinal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0307.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS C234 IS 234.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g85bf0307.dat"
               ORGANIZATION IS INDEXED ACCESS IS RANDOM
               RECORD KEY IS K1 FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05 K1 PIC X(2).
           05 D1 PIC X(7).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RK PIC 9(4).
       01  I  PIC 9.
       01  N5 PIC 9(5).
       01  I-E PIC X.
       01  N5-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "K1" TO K1.
           MOVE "Az9 " TO D1.
           MOVE LOW-VALUE TO D1(5:1).
           MOVE HIGH-VALUE TO D1(6:1).
           MOVE C234 TO D1(7:1).
           WRITE R1 INVALID KEY DISPLAY "W-INVALID".
           DISPLAY "WRITE=" FS.
           CLOSE F1.
           OPEN INPUT F1.
           MOVE SPACES TO D1.
           MOVE "K1" TO K1.
           READ F1 INVALID KEY DISPLAY "R-INVALID".
           DISPLAY "READ=" FS " " D1(1:4).
           PERFORM P2 VARYING I FROM 1 BY 1 UNTIL I > 7.
           CLOSE F1.
           EXIT PROGRAM.
       P2.
           COMPUTE N5 = FUNCTION ORD(D1(I:1)).
           MOVE I TO I-E
           MOVE N5 TO N5-E
           DISPLAY "ORD-" I-E "=" N5-E.
       END PROGRAM G85BF0307.
      *>--- test
      *> id: 1985-GR-IX_2_3_4-3
      *> rules: [1985-GR-IX.2.3.4-3]
      *> accept: [85]
      *>---
      *> §1985:IX.2.3.4 GR3 (THE FILE CONTROL ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO IXDATA
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS OUT-KEY.
           SELECT IN-FILE ASSIGN TO IXDATA
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IN-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE LABEL RECORDS ARE STANDARD.
       01  OUT-REC.
           05  OUT-KEY  PIC X.
           05  OUT-DATA PIC X(5).
       FD  IN-FILE LABEL RECORDS ARE STANDARD.
       01  IN-REC.
           05  IN-KEY   PIC X.
           05  IN-DATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE.
           MOVE "D" TO OUT-KEY.
           MOVE "DELTA" TO OUT-DATA.
           WRITE OUT-REC INVALID KEY DISPLAY "BAD WRITE".
           MOVE "A" TO OUT-KEY.
           MOVE "ALPHA" TO OUT-DATA.
           WRITE OUT-REC INVALID KEY DISPLAY "BAD WRITE".
           MOVE "B" TO OUT-KEY.
           MOVE "BRAVO" TO OUT-DATA.
           WRITE OUT-REC INVALID KEY DISPLAY "BAD WRITE".
           CLOSE OUT-FILE.
           OPEN INPUT IN-FILE.
           PERFORM READ-PARA UNTIL EOF-FLAG = "Y".
           CLOSE IN-FILE.
           EXIT PROGRAM.
       READ-PARA.
           READ IN-FILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N" DISPLAY IN-DATA.
       END PROGRAM IXSEQ.
      *>--- test
      *> id: g85_bf19_03
      *> rules: [1985-GR-IX.2.3.4-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.2.3.4 GR4 - OPTIONAL applies to a file opened INPUT, I-O
      *>   or EXTEND and is required for a file not necessarily present.
      *>   cite.py: OK §1985:IX.2.3.4 GR4 "The OPTIONAL phrase applies
      *>   only to files opened in the input, I-O, or extend mode".
      *> Derivation (each line of the .out):
      *>   OPEN INPUT absent optional: 05, §1985:IX.1.3.4 GRL2.1 "An OPEN
      *>   statement is successfully executed but the referenced optional
      *>   file is not present"; first READ: 10, §1985:IX.1.3.4 GRL2.2
      *>   "attempted for the first time on an optional input file that
      *>   is not present" (OPEN Table 1, §1985:IX.4.4.4 GR1).
      *>   OPEN I-O / EXTEND absent optional: 05 and the file is created
      *>   (§1985:IX.4.4.4 GR15
      *>   "phrase creates the file"),
      *>   so the reopen INPUT is 00; the I-O file holds no record (10),
      *>   the EXTEND file holds EX01.
      *>   OPEN OUTPUT: OPTIONAL does not apply to output mode (GR4);
      *>   Table 1 OUTPUT/unavailable "Open causes the file to be
      *>   created": 00.
      *>   OPEN INPUT of the absent non-optional REQ-IN: 35, §1985:IX.1.3.4
      *>   GRL2.4 "is attempted on a non-optional file that is not present".
      *> Why each leg can fail: an implementation that ignores OPTIONAL
      *>   gives 35 on the first three OPENs; one that applies it to
      *>   OUTPUT gives 05 there; one that does not create the file on
      *>   I-O or EXTEND gives 35 on the reopen; one that treats a
      *>   non-OPTIONAL absent file as optional gives 05 for REQ-IN.
      *> REQ-IN's 35 is a critical status, so what follows its USE
      *>   procedure is the implementor's: nothing is DISPLAYed after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1903.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL OPT-IN
               ASSIGN TO "BF1903I.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS OPT-IN-KEY
               FILE STATUS IS ST-IN.
           SELECT OPTIONAL OPT-IO
               ASSIGN TO "BF1903U.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS OPT-IO-KEY
               FILE STATUS IS ST-IO.
           SELECT OPTIONAL OPT-EX
               ASSIGN TO "BF1903E.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS OPT-EX-KEY
               FILE STATUS IS ST-EX.
           SELECT OPTIONAL OPT-OU
               ASSIGN TO "BF1903O.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS OPT-OU-KEY
               FILE STATUS IS ST-OU.
           SELECT REQ-IN
               ASSIGN TO "BF1903R.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS REQ-IN-KEY
               FILE STATUS IS ST-RQ.
       DATA DIVISION.
       FILE SECTION.
       FD  OPT-IN.
       01  OPT-IN-REC.
           05  OPT-IN-KEY PIC X(4).
       FD  OPT-IO.
       01  OPT-IO-REC.
           05  OPT-IO-KEY PIC X(4).
       FD  OPT-EX.
       01  OPT-EX-REC.
           05  OPT-EX-KEY PIC X(4).
       FD  OPT-OU.
       01  OPT-OU-REC.
           05  OPT-OU-KEY PIC X(4).
       FD  REQ-IN.
       01  REQ-IN-REC.
           05  REQ-IN-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-IN PIC XX VALUE "ZZ".
       01  ST-IO PIC XX VALUE "ZZ".
       01  ST-EX PIC XX VALUE "ZZ".
       01  ST-OU PIC XX VALUE "ZZ".
       01  ST-RQ PIC XX VALUE "ZZ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       REQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REQ-IN.
       REQ-ERR-PARA.
           DISPLAY "REQ OPEN INPUT " ST-RQ.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
      * INPUT on an absent OPTIONAL file: 05, first READ 10.
           OPEN INPUT OPT-IN.
           DISPLAY "OPT OPEN INPUT " ST-IN.
           READ OPT-IN AT END
               DISPLAY "OPT READ AT END " ST-IN.
           CLOSE OPT-IN.
      * I-O on an absent OPTIONAL file: 05 and the file is created.
           OPEN I-O OPT-IO.
           DISPLAY "OPT OPEN I-O " ST-IO.
           CLOSE OPT-IO.
           OPEN INPUT OPT-IO.
           DISPLAY "OPT I-O REOPEN " ST-IO.
           READ OPT-IO AT END
               DISPLAY "OPT I-O FILE EMPTY " ST-IO.
           CLOSE OPT-IO.
      * EXTEND on an absent OPTIONAL file: 05, created, written.
           OPEN EXTEND OPT-EX.
           DISPLAY "OPT OPEN EXTEND " ST-EX.
           MOVE "EX01" TO OPT-EX-KEY.
           WRITE OPT-EX-REC
               INVALID KEY DISPLAY "BAD WRITE".
           CLOSE OPT-EX.
           MOVE SPACES TO OPT-EX-KEY.
           OPEN INPUT OPT-EX.
           DISPLAY "OPT EXTEND REOPEN " ST-EX.
           READ OPT-EX AT END
               DISPLAY "OPT EXTEND NO RECORD".
           DISPLAY "OPT EXTEND RECORD " OPT-EX-KEY.
           CLOSE OPT-EX.
      * OUTPUT: the OPTIONAL phrase does not apply; normal create.
           OPEN OUTPUT OPT-OU.
           DISPLAY "OPT OPEN OUTPUT " ST-OU.
           CLOSE OPT-OU.
      * A file not declared OPTIONAL and not present: 35.
           OPEN INPUT REQ-IN.
           EXIT PROGRAM.
       END PROGRAM G85BF1903.
