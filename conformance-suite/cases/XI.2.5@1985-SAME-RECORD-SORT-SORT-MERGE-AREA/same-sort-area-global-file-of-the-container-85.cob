      *>--- conformance-case
      *> id: same-sort-area-global-file-of-the-container-85
      *> rules: [1985-SR-XI.2.5.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: same-sort-area-global-file-of-the-container-85-ok
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.3 SR1: "Each file-name specified in the SAME
      *> RECORD/SORT/SORT-MERGE AREA clause must be specified in the
      *> FILE-CONTROL paragraph of the same program." GF is specified
      *> in the FILE-CONTROL paragraph of the containing program and is
      *> a global name, so the contained program may reference it in a
      *> statement, but the marked clause may not name it. The control
      *> names F2 of the contained program. Fails if a compiler
      *> resolves the file-names of the clause as global names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3SGFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GF ASSIGN TO "P3SGFG.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  GF IS GLOBAL.
       01  G-R PIC X.
       PROCEDURE DIVISION.
       P0.
           CALL "P3SGFS".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3SGFS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P3SGFF.DAT".
           SELECT F2 ASSIGN TO "P3SGFH.DAT".
           SELECT SRT ASSIGN TO "P3SGFW.DAT".
       I-O-CONTROL.
<<         SAME SORT AREA FOR SRT GF.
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
       END PROGRAM P3SGFS.
       END PROGRAM P3SGFM.
