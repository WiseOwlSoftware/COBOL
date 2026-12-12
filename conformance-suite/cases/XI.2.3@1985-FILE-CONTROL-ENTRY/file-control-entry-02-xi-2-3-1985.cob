      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XI_2_3_4-1
      *> rules: [1985-GR-XI.2.3.4-1]
      *> accept: [85]
      *>---
      *> §1985:XI.2.3.4 GR1 (THE FILE CONTROL ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASGSRT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SRT-FILE.
       01  SRT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           SORT SRT-FILE ON ASCENDING KEY SRT-REC
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           EXIT PROGRAM.
       IN-PROC SECTION.
       IN-PARA.
           MOVE "BBBBB" TO SRT-REC.
           RELEASE SRT-REC.
           MOVE "AAAAA" TO SRT-REC.
           RELEASE SRT-REC.
       OUT-PROC SECTION.
       OUT-PARA.
           RETURN SRT-FILE AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N"
               DISPLAY SRT-REC
               GO TO OUT-PARA.
       OUT-EXIT.
           EXIT.
       END PROGRAM ASGSRT.
      *>--- test
      *> id: 1985-SR-XI_2_3_3-2
      *> rules: [1985-SR-XI.2.3.3-2]
      *>---
      *> §1985:XI.2.3.3 SR2 (THE FILE CONTROL ENTRY, sort-merge):
      *> "Since file-name-1 represents a sort or merge file, only the
      *> ASSIGN clause is permitted to follow file-name-1 in the
      *> FILE-CONTROL paragraph." SRT is described by an SD and its
      *> file control entry adds ORGANIZATION IS SEQUENTIAL, which
      *> the 2002 and later Format 4 prints and the 1985 format
      *> (§1985:XI.2.3.2, SELECT file-name-1 ASSIGN TO ...) does not.
      *> A refusal at 85: a compiler that accepts it fails
      *> (kb/Work PB5071).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5071SD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRT ASSIGN TO "N5071SD"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD  SRT.
       01  SRT-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
