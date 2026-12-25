      *>--- conformance-case
      *> id: same-sort-area-global-file-of-the-container-85-ok
      *> rules: [1985-SR-XI.2.5.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of same-sort-area-global-file-of-the-container-85:
      *> the clause names a file of the FILE-CONTROL paragraph of its
      *> own program, and the sort returns its two records in order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3SGFCM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GF ASSIGN TO "P3SGFCG.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  GF IS GLOBAL.
       01  G-R PIC X.
       PROCEDURE DIVISION.
       P0.
           CALL "P3SGFCS".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3SGFCS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P3SGFCF.DAT".
           SELECT F2 ASSIGN TO "P3SGFCH.DAT".
           SELECT SRT ASSIGN TO "P3SGFCW.DAT".
       I-O-CONTROL.
           SAME SORT AREA FOR SRT F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X.
       FD  F2.
       01  R2 PIC X.
       SD  SRT.
       01  S-R.
           05  S-K PIC X.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1.
           MOVE "2" TO R1.
           WRITE R1.
           MOVE "1" TO R1.
           WRITE R1.
           CLOSE F1.
           SORT SRT ON ASCENDING KEY S-K
               USING F1
               OUTPUT PROCEDURE IS OUT-S.
       M2.
           EXIT PROGRAM.
       OUT-S SECTION.
       O1.
           RETURN SRT AT END GO TO O2.
           DISPLAY S-K.
           GO TO O1.
       O2.
           EXIT.
       END PROGRAM P3SGFCS.
       END PROGRAM P3SGFCM.
