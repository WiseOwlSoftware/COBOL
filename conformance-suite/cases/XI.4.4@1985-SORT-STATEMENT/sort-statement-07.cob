      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-XI_4_4_3-7
      *> rules: [1985-SR-XI.4.4.3-7]
      *> accept: [85]
      *>---
      *> §1985:XI.4.4.3 SR7 (THE SORT STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTMFR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO TAPE1.
           SELECT OUT-FILE ASSIGN TO TAPE1.
           SELECT SORT-FILE ASSIGN TO SORTWK.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS IN-FILE OUT-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE LABEL RECORDS ARE STANDARD.
       01  IN-REC PIC X(5).
       FD  OUT-FILE LABEL RECORDS ARE STANDARD.
       01  OUT-REC PIC X(5).
       SD  SORT-FILE.
       01  SORT-REC.
           05  SORT-KEY PIC X(5).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE.
           MOVE "CHARL" TO IN-REC.
           WRITE IN-REC.
           MOVE "ALPHA" TO IN-REC.
           WRITE IN-REC.
           MOVE "BRAVO" TO IN-REC.
           WRITE IN-REC.
           CLOSE IN-FILE.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               USING IN-FILE GIVING OUT-FILE.
           OPEN INPUT OUT-FILE.
       READ-PARA.
           READ OUT-FILE AT END MOVE "Y" TO EOF-FLAG.
           IF EOF-FLAG = "N"
               DISPLAY OUT-REC
               GO TO READ-PARA.
           CLOSE OUT-FILE.
           EXIT PROGRAM.
       END PROGRAM SRTMFR.
      *>--- test
      *> id: 1985-SR-XI_4_4_3-9
      *> rules: [1985-SR-XI.4.4.3-9]
      *> portable: unverified
      *>---
      *> §1985:XI.4.4.3 SR9 (THE SORT STATEMENT). A refusal: the rule
      *> forbids line 25 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTSAME.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "INFILE".
           SELECT IN2 ASSIGN TO "IN2".
           SELECT OUT-FILE ASSIGN TO "OUTFILE".
           SELECT SRT1 ASSIGN TO "SRT1".
       I-O-CONTROL.
           SAME SORT AREA FOR SRT1 IN-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE LABEL RECORDS ARE STANDARD.
       01  IN-REC PIC X(10).
       FD  IN2 LABEL RECORDS ARE STANDARD.
       01  IN2-REC PIC X(10).
       FD  OUT-FILE LABEL RECORDS ARE STANDARD.
       01  OUT-REC PIC X(10).
       SD  SRT1.
       01  S1-REC.
           05 S1-KEY PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SRT1 ASCENDING S1-KEY USING IN-FILE GIVING OUT-FILE.
           STOP RUN.
