      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5924-seq-critical-status-continues-85
      *> rules: [1985-GR-VII.1.3.5-p3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VII.1.3.5 (cite.py: OK): "any that begin with the digit 3 or 4"
      *> 3x and 4x statuses are critical; with a FILE STATUS clause and no USE
      *> procedure the run unit continues (docs/conformance DOC-A.1-103).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRITFS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "NOSUCH85P11.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           LABEL RECORDS ARE STANDARD.
       01  SREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT SFILE.
           DISPLAY "AFTER OPEN " WS-STAT.
           READ SFILE
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "NOT AT END"
           END-READ.
           DISPLAY "AFTER READ " WS-STAT.
           EXIT PROGRAM.
       END PROGRAM CRITFS.
      *>--- test
      *> id: 1985-GR-VII_1_3_7-p1
      *> rules: [1985-GR-VII.1.3.7-p1]
      *> portable: unverified
      *>---
      *> §1985:VII.1.3.7 p1 (LANGUAGE CONCEPTS). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2026 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-12.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P09BLC.
      * 1985 VII.1.3.7 p1: "only the input-output control system may
      * change the value of LINAGE-COUNTER": a MOVE to it is refused.
      * Control: p09_linage_counter_read (the same file, read only).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P09LC.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           LINAGE IS 20 LINES.
       01  R PIC X(10).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE 5 TO LINAGE-COUNTER.
           CLOSE F.
           STOP RUN.
