      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf19_01-use-85
      *> rules: [1985-GR-VII.2.3.4-2]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR21: "For an optional file that is
      *> unavailable, the successful execution of an OPEN statement
      *> with an EXTEND or I-O phrase creates the file"
      *> OPTIONAL files that are absent open 05 for INPUT, I-O and
      *> EXTEND (the file is created for the last two) and for OUTPUT
      *> 00; the non-optional absent file ends 35 in its USE
      *> procedure.
      *> Sibling of the withdrawn g85_bf19_01 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1901U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL OPT-IN
               ASSIGN TO "BF1901I.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-IN.
           SELECT OPTIONAL OPT-IO
               ASSIGN TO "BF1901U.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-IO.
           SELECT OPTIONAL OPT-EX
               ASSIGN TO "BF1901E.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-EX.
           SELECT OPTIONAL OPT-OU
               ASSIGN TO "BF1901O.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-OU.
           SELECT REQ-IN
               ASSIGN TO "BF1901R.DAT"
               ORGANIZATION IS SEQUENTIAL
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
           EXIT PROGRAM.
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
           WRITE OPT-EX-REC.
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
       END PROGRAM G85BF1901U.
      *>--- test
      *> id: 1985-GR-VII_2_3_4-3
      *> rules: [1985-GR-VII.2.3.4-3]
      *> accept: [85]
      *>---
      *> §1985:VII.2.3.4 GR3 (THE FILE CONTROL ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASGN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "ASGNFILE".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(5).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "HELLO" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "EOF".
           DISPLAY R1.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM ASGN.
      *>--- test
      *> id: 1985-GR-VII_2_3_4-4
      *> rules: [1985-GR-VII.2.3.4-4]
      *> accept: [85]
      *>---
      *> §1985:VII.2.3.4 GR4 (THE FILE CONTROL ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPHORD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "TFILE.DAT"
               FILE STATUS IS WS-STAT
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE
           LABEL RECORDS ARE STANDARD.
       01  TREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE.
           MOVE "ABCDE" TO TREC.
           WRITE TREC.
           CLOSE TFILE.
           OPEN INPUT TFILE.
           READ TFILE AT END DISPLAY "EOF".
           DISPLAY TREC.
           DISPLAY WS-STAT.
           CLOSE TFILE.
           EXIT PROGRAM.
       END PROGRAM ALPHORD.
      *>--- test
      *> id: pb5683_assign_symbolic_character_word_85
      *> rules: [1985-SR-VII.2.3.3-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5683, the rulings of read pass 17, mechanism 5
      *> (kb/Work/PB5683/2026-11-16-rulings-code-reads-batch-17.md).
      *> The 1985 ASSIGN clause offers implementor-name-1 and literal-1
      *> at one place and leaves their allowable content to the
      *> implementor (§1985:VII.2.3.3 SR3); it does not say whether a
      *> word the program also declares as a symbolic-character is the
      *> implementor-name or the figurative constant. The register
      *> sentence of docs/conformance/7/DOC-A.1-71.md decides it: in the
      *> ASSIGN clause such a word is the implementor-name, the file's
      *> external name, as GnuCOBOL 3.2 reads it. So ASSIGN TO SYMA
      *> compiles, the file is opened, written and closed under that
      *> name, and the program prints RAN; a compiler that took SYMA as
      *> the figurative constant would refuse the clause (a figurative
      *> constant is no literal-1 there) and print nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5683SYM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYMA IS 66.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO SYMA
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(5).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT SQF.
           MOVE "HELLO" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQF.
           DISPLAY "RAN".
           EXIT PROGRAM.
       END PROGRAM PB5683SYM.
      *>--- test
      *> id: pb5802-assign-to-null-85
      *> rules: [1985-SR-VII.2.3.3-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5802 - §1985:VII.2.3.3 SR3: "The meaning and rules for
      *> the allowable content of implementor-name-1 and the value of
      *> literal-1 are defined by the implementor". NULL is no 1985
      *> reserved word (§1985:IV.4.2.2.1: reserved words and system-names
      *> form disjoint sets), so in ASSIGN TO it is implementor-name-1,
      *> as NULLS is; the program compiles and runs. At 2002 and later
      *> NULL is the reserved predefined address and ASSIGN TO NULL is
      *> refused (COBOL2576, §2023:8.4.3.10.3 SR1).
      *> The leg fails if ASSIGN TO NULL is refused at 85 (COBOL1639).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5802A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO NULL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM PB5802A.
