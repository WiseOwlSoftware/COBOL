      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_3_9_4-2
      *> rules: [1985-GR-VII.3.9.4-2]
      *> accept: [85]
      *>---
      *> §1985:VII.3.9.4 GR2 (THE VALUE OF CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALOF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO DISK1.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           LABEL RECORDS ARE STANDARD
           VALUE OF FILE-ID IS "XFILE".
       01  XF-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XF.
           MOVE "HELLO" TO XF-REC.
           WRITE XF-REC.
           CLOSE XF.
           OPEN INPUT XF.
           CALL "VALSUB".
           CLOSE XF.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM VALOF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO DISK1.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           LABEL RECORDS ARE STANDARD
           VALUE OF FILE-ID IS "XFILE".
       01  XF-REC PIC X(5).
       PROCEDURE DIVISION.
       SUB-PARA.
           READ XF AT END DISPLAY "EOF".
           DISPLAY XF-REC.
           EXIT PROGRAM.
       END PROGRAM VALSUB.
      *>--- test
      *> id: pb5300-external-value-of-differs
      *> rules: [1985-GR-VII.3.9.4-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5300. §1985:VII.3.9.4 GR2: "all VALUE OF clauses in the run
      *> unit which are associated with that file connector must be
      *> consistent. The implementor will specify the consistency rules"
      *> (docs/CONFORMANCE.md section 3.7: the same implementor-name is given
      *> the same literal). FILE-ID "A" against FILE-ID "B": refused (COBOL6847).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5300X4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5300x4.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           VALUE OF FILE-ID "A".
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT SF
           MOVE "ABCD" TO SF-REC
           WRITE SF-REC
           CLOSE SF
           OPEN INPUT SF
           CALL "P5300X4S"
           CLOSE SF
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MP5300X4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5300X4S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5300x4.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           VALUE OF FILE-ID "B".
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           READ SF AT END DISPLAY "EOF"
               NOT AT END DISPLAY "READ " SF-REC
           END-READ
           EXIT PROGRAM.
       END PROGRAM P5300X4S.
      *>--- test
      *> id: pb5362-external-value-of-same-value
      *> rules: [1985-GR-VII.3.9.4-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5362. §1985:VII.3.9.4 GR2: "all VALUE OF clauses in the run
      *> unit which are associated with that file connector must be
      *> consistent. The implementor will specify the consistency rules"
      *> (docs/CONFORMANCE.md section 3.7: every implementor-name both entries
      *> write is given the same literal-1 VALUE). GR1 makes implementor-name-1
      *> "equal to literal-1", so the rule compares values, never spellings:
      *> 7 and 007.0 are one numeric value, and SPACE and SPACES one
      *> figurative constant ("The singular and plural forms of figurative
      *> constants are equivalent", §1985:IV.4.2.2.2.3). FILE-ID is "A" in
      *> both: a COBOL-85 nonnumeric literal is delimited "at the beginning
      *> and at the end by the separator quotation mark" (§1985:IV.4.2.2.2.1),
      *> so 'A' is refused at --std 85 (kb/Work PB5160) and an alphanumeric
      *> value has one spelling in the only edition with VALUE OF.
      *> The two entries are consistent, so the run unit compiles and the
      *> called program reads the record the main program wrote.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5362V.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5362v.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           VALUE OF FILE-ID "A" RETENTION 7 OWNER SPACE.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT SF
           MOVE "ABCD" TO SF-REC
           WRITE SF-REC
           CLOSE SF
           OPEN INPUT SF
           CALL "P5362VS"
           CLOSE SF
           DISPLAY "DONE"
           EXIT PROGRAM.
       END PROGRAM MP5362V.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5362VS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "p5362v.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  SF IS EXTERNAL
           VALUE OF FILE-ID "A" RETENTION 007.0 OWNER SPACES.
       01  SF-REC PIC X(4).
       PROCEDURE DIVISION.
       P.
           READ SF AT END DISPLAY "EOF"
               NOT AT END DISPLAY "READ " SF-REC
           END-READ
           EXIT PROGRAM.
       END PROGRAM P5362VS.
      *>--- test
      *> id: 1985-SR-VII_3_9_3-1
      *> rules: [1985-SR-VII.3.9.3-1]
      *> portable: unverified
      *>---
      *> §1985:VII.3.9.3 SR1 (THE VALUE OF CLAUSE). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6849 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. VOFTEST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT F1 ASSIGN TO DISK1.
000700 DATA DIVISION.
000800 FILE SECTION.
000900 FD  F1
001000     VALUE OF ID IS WS-IX.
001100 01  F1-REC PIC X(80).
001200 WORKING-STORAGE SECTION.
001300 01  WS-NAME PIC X(8) VALUE "FILE1".
001400 01  WS-IX USAGE IS INDEX.
001500 PROCEDURE DIVISION.
001600 P1.
001700     STOP RUN.
      *>--- test
      *> id: pb5417-value-of-index-group
      *> rules: [1985-SR-VII.3.9.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5417. §1985:VII.3.9.3 SR1: "nor can data-name-1 be an item
      *> described with the USAGE IS INDEX clause". The clause may be written at
      *> a group level, where "it applies to each elementary item in the group"
      *> (§1985:VI.5.14.4 GR1), and the group's own entry is then described with
      *> it: G-IX (level 01) and H-IX (level 03) each write USAGE INDEX, so each
      *> is refused as data-name-1 (COBOL6849), as their elementary subordinates
      *> are (conformance:pb5070-value-of-index-item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5417VG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5417VG.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           VALUE OF ID IS G-IX RETENTION IS H-IX.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  G-IX USAGE INDEX.
           05  A-IX.
           05  B-IX.
       01  G.
           03  H-IX USAGE INDEX.
               05  C-IX.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VII_3_9_3-2
      *> rules: [1985-SR-VII.3.9.3-2]
      *> portable: unverified
      *>---
      *> §1985:VII.3.9.3 SR2 (THE VALUE OF CLAUSE). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6849 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. VALOF.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT F1 ASSIGN TO DISK.
000700 DATA DIVISION.
000800 FILE SECTION.
000900 FD  F1
001000     VALUE OF FILE-ID IS F1-REC.
001100 01  F1-REC PIC X(20).
001200 WORKING-STORAGE SECTION.
001300 01  WS-NAME PIC X(20) VALUE "DATA.TXT".
001400 PROCEDURE DIVISION.
001500 P1.
001600     DISPLAY "OK".
001700     STOP RUN.
