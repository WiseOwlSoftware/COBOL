      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_2_7_4-5
      *> rules: [1985-GR-VII.2.7.4-5]
      *> accept: [85]
      *>---
      *> §1985:VII.2.7.4 GR5 (THE PADDING CHARACTER CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "PADFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE
           BLOCK CONTAINS 3 RECORDS.
       01  SEQ-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE.
           MOVE "ALPHA" TO SEQ-REC.
           WRITE SEQ-REC.
           MOVE "DELTA" TO SEQ-REC.
           WRITE SEQ-REC.
           CLOSE SEQ-FILE.
           OPEN INPUT SEQ-FILE.
           READ SEQ-FILE AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N" DISPLAY SEQ-REC.
           READ SEQ-FILE AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N" DISPLAY SEQ-REC.
           READ SEQ-FILE AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "Y" DISPLAY "END".
           CLOSE SEQ-FILE.
           EXIT PROGRAM.
       END PROGRAM PADTST.
      *>--- test
      *> id: 1985-GR-VII_2_7_4-6
      *> rules: [1985-GR-VII.2.7.4-6]
      *> portable: unverified
      *>---
      *> §1985:VII.2.7.4 GR6 (THE PADDING CHARACTER CLAUSE). A refusal:
      *> the rule forbids line 8 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL1624 there; a compiler that accepts
      *> it fails. Placed from written and run by the 1985 draft triage
      *> (witnesses-85k): a draft that still mismatched in rerun-85g,
      *> corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "PADFILE"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS WS-PAD.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE IS EXTERNAL.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-PAD PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VII_2_7_3-1
      *> rules: [1985-SR-VII.2.7.3-1]
      *> portable: unverified
      *>---
      *> §1985:VII.2.7.3 SR1 (THE PADDING CHARACTER CLAUSE). A refusal:
      *> the rule forbids line 8 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL6848 there; a compiler that accepts
      *> it fails. Placed from written and run by the 1985 audit's
      *> drafts pass (a draft that mismatched on an older build, re-run
      *> to MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "OUTFILE"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS "AB".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE
           LABEL RECORDS ARE STANDARD.
       01  OUT-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5420-padding-symbolic-character
      *> rules: [1985-SR-VII.2.7.3-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5420. §1985:VII.2.7.3 SR1: "Literal-1 must be a
      *> one-character nonnumeric literal." A figurative constant may
      *> stand where a format specifies a literal (§1985:IV.4.2.2.2.3),
      *> and "[ALL] symbolic-character" is one that "Represents one or
      *> more of the character specified as the value of this
      *> symbolic-character", so PADDING CHARACTER IS SYM1 and
      *> PADDING CHARACTER IS ALL SYM1 are both legal, as QUOTE is. The
      *> clause changes no I-O here, so each file reads back what was
      *> written: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds. A compiler that read the
      *> word as data-name-1 (no data item SYM1) or refused ALL SYM1
      *> fails to translate it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5420PAD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM1 IS 43.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-A ASSIGN TO "PB5420A"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS SYM1.
           SELECT FILE-B ASSIGN TO "PB5420B"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS ALL SYM1.
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-A
           LABEL RECORDS ARE STANDARD.
       01  REC-A PIC X(4).
       FD  FILE-B
           LABEL RECORDS ARE STANDARD.
       01  REC-B PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FILE-A.
           MOVE "ABCD" TO REC-A.
           WRITE REC-A.
           CLOSE FILE-A.
           OPEN INPUT FILE-A.
           READ FILE-A AT END DISPLAY "EOF A".
           DISPLAY "A " REC-A.
           CLOSE FILE-A.
           OPEN OUTPUT FILE-B.
           MOVE "WXYZ" TO REC-B.
           WRITE REC-B.
           CLOSE FILE-B.
           OPEN INPUT FILE-B.
           READ FILE-B AT END DISPLAY "EOF B".
           DISPLAY "B " REC-B.
           CLOSE FILE-B.
           EXIT PROGRAM.
       END PROGRAM PB5420PAD.
      *>--- test
      *> id: 1985-SR-VII_2_7_3-2
      *> rules: [1985-SR-VII.2.7.3-2]
      *> accept: [85]
      *>---
      *> §1985:VII.2.7.3 SR2 (THE PADDING CHARACTER CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO SEQDATA
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS PAD-CHAR OF PAD-GROUP-A.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  PAD-GROUP-A.
           05  PAD-CHAR PIC X VALUE "*".
       01  PAD-GROUP-B.
           05  PAD-CHAR PIC X VALUE "#".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE.
           MOVE "HELLOWORLD" TO SEQ-REC.
           WRITE SEQ-REC.
           CLOSE SEQ-FILE.
           OPEN INPUT SEQ-FILE.
           READ SEQ-FILE AT END DISPLAY "EOF".
           DISPLAY SEQ-REC.
           CLOSE SEQ-FILE.
           EXIT PROGRAM.
       END PROGRAM PADTEST.
      *>--- test
      *> id: pb5499-padding-table-element
      *> rules: [1985-SR-VII.2.7.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5499. §1985:VII.2.7.3 SR2: "Data-name-1 may be qualified."
      *> The clause names no subscript, and "Each table element reference must
      *> be subscripted" (§1985:IV.4.3.8.2.3 SR4), so a data-name-1 that is a
      *> table element (PT, under OCCURS) has no legal reading: refused
      *> (COBOL6848; the subscripted form is COBOL2024).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5499.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5499.dat"
               ORGANIZATION SEQUENTIAL
               PADDING CHARACTER IS PT.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  PTAB.
           05  PT PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P.
           DISPLAY "DONE"
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VII_2_7_3-3
      *> rules: [1985-SR-VII.2.7.3-3]
      *> portable: unverified
      *>---
      *> §1985:VII.2.7.3 SR3 (THE PADDING CHARACTER CLAUSE). A refusal:
      *> the rule forbids line 8 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL6848 there; a compiler that accepts
      *> it fails. Placed from written and run by the 1985 draft triage
      *> (witnesses-85k): a draft that still mismatched in rerun-85g,
      *> corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PADTST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT OUT-FILE ASSIGN TO OUTF
000700         ORGANIZATION IS SEQUENTIAL
000800         PADDING CHARACTER IS PAD-CHAR.
000900 DATA DIVISION.
001000 FILE SECTION.
001100 FD  OUT-FILE.
001200 01  OUT-REC PIC X(10).
001300 WORKING-STORAGE SECTION.
001400 01  PAD-CHAR PIC X(2).
001500 PROCEDURE DIVISION.
001600 MAIN-PARA.
001700     STOP RUN.
      *>--- test
      *> id: pb3212-external-fd-item-padding-refused
      *> rules: [1985-SR-VII.2.7.3-3, 2002-SR-12.3.4.10.2-3]
      *> portable: unverified
      *>---
      *> kb/Work PB3212 review R1-1 (d). PB3212 made an item of an
      *> EXTERNAL file's record an external data item (ISO 2023
      *> 13.18.22.4 GR4 b), which 1985:VII.2.7.4 GR6 asks of a PADDING
      *> CHARACTER data-name-1 of an external file.  Being external does
      *> not lift 1985:VII.2.7.3 SR3: "Data-name-1 ... must not be defined
      *> in the Communication Section, the File Section, or the Report
      *> Section" (2002:12.3.4.10.2 SR3).  PADC is in PAD-FILE's record,
      *> so both programs are refused COBOL6848.  The clause is deleted
      *> from 2014.  The legal external form (an EXTERNAL working-storage
      *> item) is conformance:pb5069_external_padding_agrees.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3212F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PAD-FILE ASSIGN TO "PB3212PF.DAT".
           SELECT EXT-FILE ASSIGN TO "PB3212PX.DAT"
               PADDING CHARACTER IS PADC.
       DATA DIVISION.
       FILE SECTION.
       FD  PAD-FILE IS EXTERNAL.
       01  PAD-REC.
           05 PADC PIC X.
           05 FILLER PIC X(9).
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A".
           CALL "PB3212G".
           STOP RUN.
       END PROGRAM PB3212F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3212G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PAD-FILE ASSIGN TO "PB3212PF.DAT".
           SELECT EXT-FILE ASSIGN TO "PB3212PX.DAT"
               PADDING CHARACTER IS PADC.
       DATA DIVISION.
       FILE SECTION.
       FD  PAD-FILE IS EXTERNAL.
       01  PAD-REC.
           05 PADC PIC X.
           05 FILLER PIC X(9).
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "B".
           EXIT PROGRAM.
       END PROGRAM PB3212G.
