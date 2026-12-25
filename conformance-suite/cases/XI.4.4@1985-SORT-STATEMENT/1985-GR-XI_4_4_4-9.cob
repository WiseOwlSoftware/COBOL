      *>--- conformance-case
      *> id: 1985-GR-XI_4_4_4-9
      *> rules: [1985-GR-XI.4.4.4-9, 1985-GR-XI.4.4.4-6,
      *>    1985-GR-XI.1.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The second SORT has an output procedure, which opens the USING
      *> file: status 00. GR9 c: the termination of the file "is
      *> performed before the file referenced by file-name-1 is sequenced
      *> by the SORT statement"; GR6 a: "When this phase terminates, the
      *> file referenced by file-name-2 is not in the open mode." A file
      *> that stays open until the SORT statement ends gives 41.
      *> §1985:XI.4.4.4 GR9 (THE SORT STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTUSE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "INFILE" FILE STATUS IS IN-FS.
           SELECT OUT-FILE ASSIGN TO "OUTFILE".
           SELECT SRT-FILE ASSIGN TO "SRTWORK".
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC PIC X(5).
       FD  OUT-FILE.
       01  OUT-REC PIC X(5).
       SD  SRT-FILE.
       01  SRT-REC.
           05 SRT-KEY PIC X(5).
       WORKING-STORAGE SECTION.
       01  IN-FS PIC XX.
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
           SORT SRT-FILE ON ASCENDING KEY SRT-KEY
               USING IN-FILE GIVING OUT-FILE.
           OPEN INPUT OUT-FILE.
           READ OUT-FILE AT END DISPLAY "END".
           DISPLAY OUT-REC.
           READ OUT-FILE AT END DISPLAY "END".
           DISPLAY OUT-REC.
           READ OUT-FILE AT END DISPLAY "END".
           DISPLAY OUT-REC.
           READ OUT-FILE AT END DISPLAY "END".
           CLOSE OUT-FILE.
           OPEN INPUT IN-FILE.
           READ IN-FILE AT END DISPLAY "NONE".
           DISPLAY IN-REC.
           CLOSE IN-FILE.
           SORT SRT-FILE ON ASCENDING KEY SRT-KEY
               USING IN-FILE OUTPUT PROCEDURE IS OUT-PARA.
           STOP RUN.
       OUT-PARA.
           MOVE "??" TO IN-FS.
           OPEN INPUT IN-FILE.
           DISPLAY "OPEN IN THE OUTPUT PROCEDURE " IN-FS.
           CLOSE IN-FILE.
           RETURN SRT-FILE AT END DISPLAY "END".
           DISPLAY SRT-REC.
