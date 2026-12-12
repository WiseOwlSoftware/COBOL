      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VII_2_12_2
      *> rules: [1985-FMT-VII.2.12.2]
      *> portable: unverified
      *>---
      *> §1985:VII.2.12.2 (THE RERUN CLAUSE). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6496 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RERUNT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO DISK1.
       I-O-CONTROL.
           RERUN ON RERUN-DEV EVERY 100 RECORDS.
       DATA DIVISION.
       FILE SECTION.
       FD  INFILE
           LABEL RECORDS ARE STANDARD.
       01  INREC PIC X(80).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VII_2_12_4-1
      *> rules: [1985-GR-VII.2.12.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.2.12.4 GR1 (THE RERUN CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RERUNT.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT OUTFILE ASSIGN TO OUTDD
000700         ORGANIZATION IS SEQUENTIAL.
000710     SELECT RRFILE ASSIGN TO RRDD
000720         ORGANIZATION IS SEQUENTIAL.
000800 I-O-CONTROL.
000900     RERUN ON RRFILE EVERY END OF REEL OF OUTFILE.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  OUTFILE
001300     LABEL RECORDS ARE STANDARD.
001400 01  OUT-REC PIC X(10).
001410 FD  RRFILE
001420     LABEL RECORDS ARE STANDARD.
001430 01  RR-REC PIC X(10).
001500 PROCEDURE DIVISION.
001600 MAIN-PARA.
001700     OPEN OUTPUT RRFILE OUTFILE.
001800     MOVE "RECORD 001" TO OUT-REC.
001900     WRITE OUT-REC.
002000     CLOSE OUTFILE RRFILE.
002100     DISPLAY "RERUN OK".
002200     EXIT PROGRAM.
       END PROGRAM RERUNT.
      *>--- test
      *> id: 1985-GR-VII_2_12_4-2
      *> rules: [1985-GR-VII.2.12.4-2]
      *> accept: [85]
      *>---
      *> §1985:VII.2.12.4 GR2 (THE RERUN CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RERUNA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUTF ASSIGN TO OUTDATA
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           RERUN EVERY END OF REEL OF OUTF.
       DATA DIVISION.
       FILE SECTION.
       FD  OUTF.
       01  OUT-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUTF.
           MOVE "RECORD-ONE" TO OUT-REC.
           WRITE OUT-REC.
           CLOSE OUTF.
           DISPLAY "RERUN DONE".
           EXIT PROGRAM.
       END PROGRAM RERUNA.
      *>--- test
      *> id: 1985-SR-VII_2_12_3-1
      *> rules: [1985-SR-VII.2.12.3-1]
      *> portable: unverified
      *>---
      *> §1985:VII.2.12.3 SR1 (THE RERUN CLAUSE). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6529 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RERUNT.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT DATF ASSIGN TO DATAFILE.
000700     SELECT CHKF ASSIGN TO CHKFILE.
000800     SELECT RELF ASSIGN TO RELFILE
000900         ORGANIZATION IS RELATIVE.
001000 I-O-CONTROL.
001100     RERUN ON RELF EVERY END OF REEL OF DATF.
001200 DATA DIVISION.
001300 FILE SECTION.
001400 FD  DATF LABEL RECORDS ARE STANDARD.
001500 01  DAT-REC PIC X(80).
001600 FD  CHKF LABEL RECORDS ARE STANDARD.
001700 01  CHK-REC PIC X(80).
001800 FD  RELF LABEL RECORDS ARE STANDARD.
001900 01  REL-REC PIC X(80).
002000 PROCEDURE DIVISION.
002100 MAIN-PARA.
002200     STOP RUN.
      *>--- test
      *> id: pb5312-rerun-on-sort-file
      *> rules: [1985-SR-VII.2.12.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5312 - §1985:VII.2.12.3 SR1: file-name-1 of the RERUN clause is the sort file SRTF.
      *> A sort-merge file has no organization (its file control entry admits only ASSIGN, §1985:XI.2.3.3 SR2), so
      *> it is no "sequentially organized file". COBOL6529, as for a relative file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5312A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CKPT ASSIGN TO "PB5312AC.DAT".
           SELECT SRTF ASSIGN TO "PB5312AS.TMP".
       I-O-CONTROL.
           RERUN ON SRTF EVERY END OF REEL OF CKPT.
       DATA DIVISION.
       FILE SECTION.
       FD  CKPT.
       01  CKPT-REC PIC X(4).
       SD  SRTF.
       01  SRTF-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PB5312A RAN".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VII_2_12_3-2
      *> rules: [1985-SR-VII.2.12.3-2]
      *> portable: unverified
      *>---
      *> §1985:VII.2.12.3 SR2 (THE RERUN CLAUSE). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6529 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RERUNT.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT CKPT ASSIGN TO DISK1.
000700     SELECT SEQF ASSIGN TO DISK2.
000800     SELECT RELF ASSIGN TO DISK3
000900         ORGANIZATION IS RELATIVE
001000         ACCESS MODE IS SEQUENTIAL.
001100 I-O-CONTROL.
001200     RERUN ON CKPT EVERY END OF REEL OF RELF.
001300 DATA DIVISION.
001400 FILE SECTION.
001500 FD  CKPT.
001600 01  CKPT-REC PIC X(80).
001700 FD  SEQF.
001800 01  SEQF-REC PIC X(80).
001900 FD  RELF.
002000 01  RELF-REC PIC X(80).
002100 PROCEDURE DIVISION.
002200 MAIN-PARA.
002300     DISPLAY "OK".
002400     STOP RUN.
      *>--- test
      *> id: pb5312-rerun-end-of-reel-of-sort-file
      *> rules: [1985-SR-VII.2.12.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5312 - §1985:VII.2.12.3 SR2: file-name-2 of the END OF REEL phrase is the sort file SRTF.
      *> A sort-merge file has no organization (its file control entry admits only ASSIGN, §1985:XI.2.3.3 SR2), so
      *> it is no "sequentially organized file". COBOL6529, as for a relative file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5312B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CKPT ASSIGN TO "PB5312BC.DAT".
           SELECT SRTF ASSIGN TO "PB5312BS.TMP".
       I-O-CONTROL.
           RERUN ON CKPT EVERY END OF REEL OF SRTF.
       DATA DIVISION.
       FILE SECTION.
       FD  CKPT.
       01  CKPT-REC PIC X(4).
       SD  SRTF.
       01  SRTF-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PB5312B RAN".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VII_2_12_3-3
      *> rules: [1985-SR-VII.2.12.3-3]
      *> portable: unverified
      *>---
      *> §1985:VII.2.12.3 SR3 (THE RERUN CLAUSE). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6530 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RERUNT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO DISK1.
       I-O-CONTROL.
           RERUN EVERY 100 RECORDS OF INFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  INFILE LABEL RECORDS ARE STANDARD.
       01  INREC PIC X(80).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VII_2_12_3-4
      *> rules: [1985-SR-VII.2.12.3-4]
      *> portable: unverified
      *>---
      *> §1985:VII.2.12.3 SR4 (THE RERUN CLAUSE). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6531 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RERUNT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO DISK1.
           SELECT OUT-FILE ASSIGN TO DISK2.
       I-O-CONTROL.
           RERUN ON SYSCKPT EVERY 100 RECORDS OF IN-FILE
           RERUN ON SYSCKPT EVERY 200 RECORDS OF IN-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE
           LABEL RECORDS ARE STANDARD.
       01  IN-REC PIC X(80).
       FD  OUT-FILE
           LABEL RECORDS ARE STANDARD.
       01  OUT-REC PIC X(80).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VII_2_12_3-5
      *> rules: [1985-SR-VII.2.12.3-5]
      *> portable: unverified
      *>---
      *> §1985:VII.2.12.3 SR5 (THE RERUN CLAUSE). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6531 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RERUNT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1.
       I-O-CONTROL.
           RERUN ON SYSCKPT EVERY 10 CLOCK-UNITS
           RERUN ON SYSCKPT EVERY 20 CLOCK-UNITS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
