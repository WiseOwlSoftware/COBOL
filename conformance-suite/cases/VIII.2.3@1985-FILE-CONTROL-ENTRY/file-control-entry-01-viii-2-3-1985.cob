      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VIII_2_3_2
      *> rules: [1985-FMT-VIII.2.3.2]
      *> portable: unverified
      *>---
      *> §1985:VIII.2.3.2 (THE FILE CONTROL ENTRY). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0863 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN "F1" RELATIVE ACCESS RANDOM.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       77  K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: pb5565-padding-on-relative-85
      *> rules: [1985-FMT-VIII.2.3.2]
      *>---
      *> kb/Work PB5565. §1985:VIII.2.3.2 prints the relative file control
      *> entry with no PADDING CHARACTER clause; the clause "specifies
      *> the character which is to be used for block padding on
      *> sequential files" (§1985:VII.2.7.4 GR1), so it belongs to the
      *> sequential entry alone. WiseOwl refuses the clause below at
      *> 85 with COBOL2912; a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5565VIIIP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5565VIII"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS FK
               PADDING CHARACTER IS "*".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05 FA PIC XX.
       WORKING-STORAGE SECTION.
       01  FK PIC 9(2).
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VIII_2_3_4-1
      *> rules: [1985-GR-VIII.2.3.4-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VIII.2.3.4 GR1 (THE FILE CONTROL ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL REL-FILE ASSIGN TO "RELFILE"
               RESERVE 2 AREAS
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE IS EXTERNAL.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  REL-KEY PIC 9(4) EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE 3 TO REL-KEY.
           MOVE "ALPHA" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           CALL "SUBPGM".
           CLOSE REL-FILE.
           DISPLAY "MAIN CLOSED THE FILE".
           STOP RUN.
       END PROGRAM MAINPGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL REL-FILE ASSIGN TO "RELFILE"
               RESERVE 2 AREAS
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE IS EXTERNAL.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  REL-KEY PIC 9(4) EXTERNAL.
       PROCEDURE DIVISION.
       SUB-PARA.
           READ REL-FILE
               INVALID KEY DISPLAY "READ FAILED"
               NOT INVALID KEY DISPLAY "SUB READ " REL-REC.
           EXIT PROGRAM.
       END PROGRAM SUBPGM.
      *>--- test
      *> id: pb5311-external-reserve-differs-from-default
      *> rules: [1985-GR-VIII.2.3.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5311. RESERVE 3 AREAS in one entry and no RESERVE
      *> clause (the implementor's one area, §1985:VII.2.9.3 GR1) in the
      *> other are not "The same value for integer-1 in the RESERVE
      *> clause" (§1985:VIII.2.3.4 GR1): COBOL6847 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5311NMAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL REL-FILE ASSIGN TO "PB5311NF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE IS EXTERNAL.
       01  REL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  REL-KEY PIC 9(4) EXTERNAL.
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "PB5311NSUB"
           STOP RUN.
       END PROGRAM PB5311NMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5311NSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL REL-FILE ASSIGN TO "PB5311NF"
               RESERVE 3 AREAS
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE IS EXTERNAL.
       01  REL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  REL-KEY PIC 9(4) EXTERNAL.
       PROCEDURE DIVISION.
       P-SUB.
           EXIT PROGRAM.
       END PROGRAM PB5311NSUB.
      *>--- test
      *> id: pb5311-external-reserve-and-delimiter-defaults
      *> rules: [1985-GR-VIII.2.3.4-1, DOC-A.1-149]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB5311. The entries of an external file connector agree
      *> when they specify "The same value for integer-1 in the RESERVE
      *> clause" (§1985:VIII.2.3.4 GR1), and a clause the entry omits has
      *> the implementor's value (§1985:VII.2.9.3 GR1: "the number of
      *> input-output areas allocated is specified by the implementor";
      *> the implementor's is one area, DOC-A.1-164), so an entry with no
      *> RESERVE clause and one that writes RESERVE 1 AREA specify the
      *> same connector, and so do an omitted RECORD DELIMITER clause and
      *> STANDARD-1, which is declined and leaves the implementor's
      *> method in force (§1985:VII.2.8.4 GR4; kb/Work PB5844).
      *> MAIN writes the relative file with neither clause; SUBPGM reads
      *> it with both written. Both compile and run. The sequential
      *> file's RECORD CONTAINS 1 TO 4 clause gives it variable length
      *> records (Annex A.1 item 148), the only records the clause "may
      *> be specified" for (§1985:VII.2.8.3 SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5311MAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL REL-FILE ASSIGN TO "PB5311XF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS REL-KEY.
           SELECT SEQ-FILE ASSIGN TO "PB5311XS".
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE IS EXTERNAL.
       01  REL-REC PIC X(4).
       FD  SEQ-FILE IS EXTERNAL
           RECORD CONTAINS 1 TO 4 CHARACTERS.
       01  SEQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  REL-KEY PIC 9(4) EXTERNAL.
       PROCEDURE DIVISION.
       P-MAIN.
           OPEN OUTPUT REL-FILE
           MOVE "WXYZ" TO REL-REC
           WRITE REL-REC INVALID KEY DISPLAY "WRITE FAILED" END-WRITE
           CLOSE REL-FILE
           OPEN OUTPUT SEQ-FILE
           MOVE "ABCD" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT REL-FILE
           OPEN INPUT SEQ-FILE
           CALL "PB5311SUB"
           CLOSE REL-FILE
           CLOSE SEQ-FILE
           DISPLAY "MAIN DONE"
           STOP RUN.
       END PROGRAM PB5311MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5311SUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL REL-FILE ASSIGN TO "PB5311XF"
               RESERVE 1 AREA
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS REL-KEY.
           SELECT SEQ-FILE ASSIGN TO "PB5311XS"
               RECORD DELIMITER IS STANDARD-1.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE IS EXTERNAL.
       01  REL-REC PIC X(4).
       FD  SEQ-FILE IS EXTERNAL
           RECORD CONTAINS 1 TO 4 CHARACTERS.
       01  SEQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  REL-KEY PIC 9(4) EXTERNAL.
       PROCEDURE DIVISION.
       P-SUB.
           READ REL-FILE AT END DISPLAY "SUB EOF"
               NOT AT END DISPLAY "SUB READ " REL-REC
           END-READ
           READ SEQ-FILE AT END DISPLAY "SUB EOF"
               NOT AT END DISPLAY "SUB READ " SEQ-REC
           END-READ
           EXIT PROGRAM.
       END PROGRAM PB5311SUB.
      *>--- test
      *> id: g85_bf03_06
      *> rules: [1985-GR-VIII.2.3.4-2]
      *> accept: [85]
      *> portable: unverified
      *> main: yes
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
      *> §1985:VIII.2.3.4 GR2 - the native character set is assumed for
      *> data on the external media of a relative file (it has no
      *> CODE-SET clause). Each character written therefore reaches the
      *> medium and returns unconverted: D1 holds "Az9", a space,
      *> LOW-VALUE (native ordinal 1), HIGH-VALUE (native ordinal
      *> 65536) and the character of native ordinal 234 (SYMBOLIC
      *> CHARACTERS, §1985:VI.4.5.4 GR8). Each is read back
      *> and its ORD (native sequence, §1985:VI.4.4.4 GR6) printed;
      *> any conversion on the way out or back changes an ordinal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0306.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS C234 IS 234.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g85bf0306.dat"
               ORGANIZATION IS RELATIVE ACCESS IS RANDOM
               RELATIVE KEY IS RK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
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
           MOVE 1 TO RK.
           MOVE "Az9 " TO D1.
           MOVE LOW-VALUE TO D1(5:1).
           MOVE HIGH-VALUE TO D1(6:1).
           MOVE C234 TO D1(7:1).
           WRITE R1 INVALID KEY DISPLAY "W-INVALID".
           DISPLAY "WRITE=" FS.
           CLOSE F1.
           OPEN INPUT F1.
           MOVE SPACES TO D1.
           MOVE 1 TO RK.
           READ F1 INVALID KEY DISPLAY "R-INVALID".
           DISPLAY "READ=" FS " " D1(1:4).
           PERFORM P2 VARYING I FROM 1 BY 1 UNTIL I > 7.
           CLOSE F1.
           STOP RUN.
       P2.
           COMPUTE N5 = FUNCTION ORD(D1(I:1)).
           MOVE I TO I-E
           MOVE N5 TO N5-E
           DISPLAY "ORD-" I-E "=" N5-E.
      *>--- test
      *> id: g85_bf19_02
      *> rules: [1985-GR-VIII.2.3.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.2.3.4 GR3 - OPTIONAL applies to a file opened INPUT, I-O
      *>   or EXTEND and is required for a file not necessarily present.
      *>   cite.py: OK §1985:VIII.2.3.4 GR3 "The OPTIONAL phrase applies
      *>   only to files opened in the input, I-O, or extend mode".
      *> Derivation (each line of the .out):
      *>   OPEN INPUT absent optional: 05, §1985:VIII.1.3.4 GRL2.1 "An OPEN
      *>   statement is successfully executed but the referenced optional
      *>   file is not present"; first READ: 10, §1985:VIII.1.3.4 GRL2.2
      *>   "attempted for the first time on an optional input file that
      *>   is not present" (OPEN Table 1, §1985:VIII.4.4.4 GR1).
      *>   OPEN I-O / EXTEND absent optional: 05 and the file is created
      *>   (§1985:VIII.4.4.4 GR15
      *>   "phrase creates the file"),
      *>   so the reopen INPUT is 00; the I-O file holds no record (10),
      *>   the EXTEND file holds EX01.
      *>   OPEN OUTPUT: OPTIONAL does not apply to output mode (GR3);
      *>   Table 1 OUTPUT/unavailable "Open causes the file to be
      *>   created": 00.
      *>   OPEN INPUT of the absent non-optional REQ-IN: 35, §1985:VIII.1.3.4
      *>   GRL2.4 "is attempted on a non-optional file that is not present".
      *> Why each leg can fail: an implementation that ignores OPTIONAL
      *>   gives 35 on the first three OPENs; one that applies it to
      *>   OUTPUT gives 05 there; one that does not create the file on
      *>   I-O or EXTEND gives 35 on the reopen; one that treats a
      *>   non-OPTIONAL absent file as optional gives 05 for REQ-IN.
      *> REQ-IN's 35 is a critical status, so what follows its USE
      *>   procedure is the implementor's: nothing is DISPLAYed after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1902.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL OPT-IN
               ASSIGN TO "BF1902I.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-IN.
           SELECT OPTIONAL OPT-IO
               ASSIGN TO "BF1902U.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-IO.
           SELECT OPTIONAL OPT-EX
               ASSIGN TO "BF1902E.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-EX.
           SELECT OPTIONAL OPT-OU
               ASSIGN TO "BF1902O.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-OU.
           SELECT REQ-IN
               ASSIGN TO "BF1902R.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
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
       END PROGRAM G85BF1902.
      *>--- test
      *> id: g85_bf19_02-use-85
      *> rules: [1985-GR-VIII.2.3.4-3]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of g85_bf19_02: the one critical status of the run (35 of the absent
      *> non-optional file, the last statement) is displayed by its USE procedure, which ends the run unit with
      *> STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
      *> §1985:VIII.2.3.4 GR3 - OPTIONAL applies to a file opened INPUT, I-O
      *>   or EXTEND and is required for a file not necessarily present.
      *>   cite.py: OK §1985:VIII.2.3.4 GR3 "The OPTIONAL phrase applies
      *>   only to files opened in the input, I-O, or extend mode".
      *> Derivation (each line of the .out):
      *>   OPEN INPUT absent optional: 05, §1985:VIII.1.3.4 GRL2.1 "An OPEN
      *>   statement is successfully executed but the referenced optional
      *>   file is not present"; first READ: 10, §1985:VIII.1.3.4 GRL2.2
      *>   "attempted for the first time on an optional input file that
      *>   is not present" (OPEN Table 1, §1985:VIII.4.4.4 GR1).
      *>   OPEN I-O / EXTEND absent optional: 05 and the file is created
      *>   (§1985:VIII.4.4.4 GR15
      *>   "phrase creates the file"),
      *>   so the reopen INPUT is 00; the I-O file holds no record (10),
      *>   the EXTEND file holds EX01.
      *>   OPEN OUTPUT: OPTIONAL does not apply to output mode (GR3);
      *>   Table 1 OUTPUT/unavailable "Open causes the file to be
      *>   created": 00.
      *>   OPEN INPUT of the absent non-optional REQ-IN: 35, §1985:VIII.1.3.4
      *>   GRL2.4 "is attempted on a non-optional file that is not present".
      *> Why each leg can fail: an implementation that ignores OPTIONAL
      *>   gives 35 on the first three OPENs; one that applies it to
      *>   OUTPUT gives 05 there; one that does not create the file on
      *>   I-O or EXTEND gives 35 on the reopen; one that treats a
      *>   non-OPTIONAL absent file as optional gives 05 for REQ-IN.
      *> REQ-IN's 35 is a critical status, so what follows its USE
      *>   procedure is the implementor's: nothing is DISPLAYed after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF192U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL OPT-IN
               ASSIGN TO "BF1902I.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-IN.
           SELECT OPTIONAL OPT-IO
               ASSIGN TO "BF1902U.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-IO.
           SELECT OPTIONAL OPT-EX
               ASSIGN TO "BF1902E.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-EX.
           SELECT OPTIONAL OPT-OU
               ASSIGN TO "BF1902O.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-OU.
           SELECT REQ-IN
               ASSIGN TO "BF1902R.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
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
           STOP RUN.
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
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VIII_2_3_4-4
      *> rules: [1985-GR-VIII.2.3.4-4]
      *> accept: [85]
      *>---
      *> §1985:VIII.2.3.4 GR4 (THE FILE CONTROL ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELASG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE "RECORD-ONE" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE AT END DISPLAY "NO RECORD".
           DISPLAY REL-REC.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM RELASG.
      *>--- test
      *> id: g85_f17_04
      *> rules: [1985-GR-VIII.2.3.4-6]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VIII.2.3.4 GR6 - the FILE STATUS clause of a relative file
      *> is the Sequential I-O clause, its content the relative I-O status
      *> (§1985:VIII.1.3.4). Each statement's value: OPEN 00, WRITE 00,
      *> a WRITE of an existing relative record number 22, READ of an
      *> absent record 23, READ of a present one 00, CLOSE 00. Each status
      *> item is set to XX first, so an item left unchanged shows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1704.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-F ASSIGN TO "G85F17RS.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-F.
       01  RL-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4).
       01  ST PIC XX.
       PROCEDURE DIVISION.
       P1.
           MOVE "XX" TO ST.
           OPEN OUTPUT REL-F.
           DISPLAY "OPEN OUTPUT " ST.
           MOVE 1 TO RK.
           MOVE "REC001" TO RL-REC.
           MOVE "XX" TO ST.
           WRITE RL-REC INVALID KEY DISPLAY "INVALID 1".
           DISPLAY "WRITE 1 " ST.
           MOVE "REC999" TO RL-REC.
           MOVE "XX" TO ST.
           WRITE RL-REC INVALID KEY DISPLAY "INVALID DUP".
           DISPLAY "WRITE DUP " ST.
           MOVE "XX" TO ST.
           CLOSE REL-F.
           DISPLAY "CLOSE " ST.
           MOVE "XX" TO ST.
           OPEN INPUT REL-F.
           DISPLAY "OPEN INPUT " ST.
           MOVE 5 TO RK.
           MOVE "XX" TO ST.
           READ REL-F INVALID KEY DISPLAY "INVALID 5".
           DISPLAY "READ 5 " ST.
           MOVE 1 TO RK.
           MOVE "XX" TO ST.
           READ REL-F INVALID KEY DISPLAY "INVALID 1".
           DISPLAY "READ 1 " ST " " RL-REC.
           CLOSE REL-F.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VIII_2_3_4-7
      *> rules: [1985-GR-VIII.2.3.4-7]
      *> accept: [85]
      *>---
      *> §1985:VIII.2.3.4 GR7 (THE FILE CONTROL ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELGR7.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "RELGR7"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           LABEL RECORDS ARE STANDARD.
       01  RREC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           MOVE "ABCDEFGHIJ" TO RREC.
           WRITE RREC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE RFILE.
           DISPLAY "RELATIVE OK".
           EXIT PROGRAM.
       END PROGRAM RELGR7.
      *>--- test
      *> id: g85_bf21_05
      *> rules: [1985-GR-VIII.2.3.4-7]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VIII.2.3.4 GR7 - the ACCESS MODE clause and the
      *> ORGANIZATION IS RELATIVE clause of the relative file control
      *> entry, in the forms the following pages present: ORGANIZATION
      *> IS RELATIVE and the bare RELATIVE; ACCESS MODE IS RANDOM, IS
      *> DYNAMIC (with IS and MODE omitted) and IS SEQUENTIAL, each with
      *> RELATIVE KEY, and the clause omitted. One physical file is
      *> written by key in random mode (5, 2, 7) and read back through
      *> each entry: §1985:VIII.2.4.4 GR1 and GR2 (omitted clause is
      *> sequential, ascending relative record number: the "SEQ" lines),
      *> GR4 with §1985:VIII.4.5.4 GR15 and GR13 (dynamic: a keyed READ
      *> then READ NEXT: the "DYN" lines), §1985:VIII.4.5.4 GR14 (the
      *> sequential READ returns the number in the key: the "SQK"
      *> lines). A refused form, a wrong default access mode or a
      *> clause bound to the wrong key item changes the output.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2105.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-RND ASSIGN TO "BF2105.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K-RND.
           SELECT F-SEQ ASSIGN TO "BF2105.DAT"
               RELATIVE.
           SELECT F-DYN ASSIGN TO "BF2105.DAT"
               ORGANIZATION RELATIVE
               ACCESS DYNAMIC RELATIVE K-DYN.
           SELECT F-SQK ASSIGN TO "BF2105.DAT"
               ACCESS MODE IS SEQUENTIAL RELATIVE KEY IS K-SQK
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  F-RND.
       01  RND-REC              PIC X(6).
       FD  F-SEQ.
       01  SEQ-REC              PIC X(6).
       FD  F-DYN.
       01  DYN-REC              PIC X(6).
       FD  F-SQK.
       01  SQK-REC              PIC X(6).
       WORKING-STORAGE SECTION.
       01  K-RND                PIC 99.
       01  K-DYN                PIC 99.
       01  K-SQK                PIC 99.
       01  WS-EOF               PIC X VALUE "N".
       01  K-DYN-E PIC Z9.
       01  K-SQK-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F-RND.
           MOVE 5 TO K-RND.
           MOVE "FIVE" TO RND-REC.
           WRITE RND-REC INVALID KEY DISPLAY "W5 INVALID".
           MOVE 2 TO K-RND.
           MOVE "TWO" TO RND-REC.
           WRITE RND-REC INVALID KEY DISPLAY "W2 INVALID".
           MOVE 7 TO K-RND.
           MOVE "SEVEN" TO RND-REC.
           WRITE RND-REC INVALID KEY DISPLAY "W7 INVALID".
           CLOSE F-RND.
           OPEN INPUT F-SEQ.
           MOVE "N" TO WS-EOF.
           PERFORM READ-SEQ UNTIL WS-EOF = "Y".
           CLOSE F-SEQ.
           OPEN INPUT F-DYN.
           MOVE 5 TO K-DYN.
           READ F-DYN INVALID KEY DISPLAY "DYN KEY 05 INVALID".
           MOVE K-DYN TO K-DYN-E
           DISPLAY "DYN KEY " K-DYN-E " [" DYN-REC "]".
           READ F-DYN NEXT AT END DISPLAY "DYN NEXT END".
           MOVE K-DYN TO K-DYN-E
           DISPLAY "DYN NEXT " K-DYN-E " [" DYN-REC "]".
           READ F-DYN NEXT AT END DISPLAY "DYN NEXT END".
           CLOSE F-DYN.
           OPEN INPUT F-SQK.
           MOVE "N" TO WS-EOF.
           PERFORM READ-SQK UNTIL WS-EOF = "Y".
           CLOSE F-SQK.
           STOP RUN.
       READ-SEQ.
           READ F-SEQ
               AT END
                   MOVE "Y" TO WS-EOF
                   DISPLAY "SEQ END"
               NOT AT END
                   DISPLAY "SEQ [" SEQ-REC "]"
           END-READ.
       READ-SQK.
           READ F-SQK
               AT END
                   MOVE "Y" TO WS-EOF
                   DISPLAY "SQK END"
               NOT AT END
                   MOVE K-SQK TO K-SQK-E
                   DISPLAY "SQK " K-SQK-E " [" SQK-REC "]"
           END-READ.
