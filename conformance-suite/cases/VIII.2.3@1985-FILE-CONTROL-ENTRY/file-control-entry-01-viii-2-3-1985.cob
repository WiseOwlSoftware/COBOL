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
           EXIT PROGRAM.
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
