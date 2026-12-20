      *>--- conformance-case
      *> id: SR-14_9_6_3-3
      *> rules: [SR-14.9.6.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.6.3 SR3 (CLOSE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: in Format 3 of PERFORM the phrase WHEN
      *> EXCEPTION is followed by file-names or INPUT, OUTPUT, IO,
      *> EXTEND; an exception-name follows WHEN directly
      *> (§2023:14.9.28.2 Format 3), so WHEN EXCEPTION EC-I-O named a
      *> file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSPERF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "CLSF1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "CLSF2.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       FD  F2.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           OPEN OUTPUT F2
           PERFORM
               CLOSE F1
               CLOSE F2
           WHEN EC-I-O
               DISPLAY "EXCEPTION"
           FINALLY
               DISPLAY "FINALLY"
           END-PERFORM
           DISPLAY FS1
           DISPLAY FS2
           STOP RUN.
