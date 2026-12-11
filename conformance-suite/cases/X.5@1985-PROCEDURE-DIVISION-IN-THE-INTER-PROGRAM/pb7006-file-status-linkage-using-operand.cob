      *>--- conformance-case
      *> id: pb7006-file-status-linkage-using-operand
      *> rules: [1985-GR-X.5.1-4]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The control of pb7006-file-status-linkage-not-referenceable:
      *> LFS is an operand of the USING phrase (§1985:X.5.1 GR4 leg a),
      *> so OPEN, WRITE and CLOSE of F1 may update it. Each succeeds
      *> and updates LFS with the I-O status 00 (§1985:VII.2.5.4 GR1):
      *> the callee reads "00" after OPEN and after WRITE, and the
      *> caller's W-ST reads "00" after the call.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7006P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-REC PIC X(4) VALUE "ABCD".
       01  W-ST PIC XX VALUE "XX".
       PROCEDURE DIVISION.
       P0.
           CALL "PB7006S" USING W-REC W-ST.
           DISPLAY "STATUS " W-ST.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7006S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7006P.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS LFS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1R PIC X(4).
       LINKAGE SECTION.
       01  L1 PIC X(4).
       01  LFS PIC XX.
       PROCEDURE DIVISION USING L1 LFS.
       P1.
           OPEN OUTPUT F1.
           DISPLAY "OPEN " LFS.
           MOVE L1 TO F1R.
           WRITE F1R.
           DISPLAY "WRITE " LFS.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM PB7006S.
       END PROGRAM PB7006P.
