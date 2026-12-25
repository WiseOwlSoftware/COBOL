      *>--- conformance-case
      *> id: pb5669-function-arg-bit-slice-length-literal-control
      *> rules: [2002-SR-8.4.2.2.2-12, 2014-SR-8.4.2.2.2-14,
      *>    SR-8.4.3.2.3-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb5669-function-arg-bit-slice-length-data-name-refused: the same
      *> program with a literal as the length. The slice begins at the
      *> ninth bit, a byte boundary, and is the second byte.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. N5669HF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-G PIC 1 USAGE BIT ANY LENGTH.
       01 L-R PIC 1(8).
       PROCEDURE DIVISION USING BY REFERENCE L-G RETURNING L-R.
           MOVE L-G TO L-R
           GOBACK.
       END FUNCTION N5669HF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5669HM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION N5669HF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9(2) VALUE 8.
       01 BG.
          05 B16 PIC 1(16) USAGE BIT VALUE B"1111000010100011".
       01 WR PIC 1(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION N5669HF (B16 (9:8)) TO WR
           IF WR = B"10100011"
              DISPLAY "R=SECOND BYTE"
           ELSE
              DISPLAY "R=OTHER"
           END-IF
           STOP RUN.
       END PROGRAM N5669HM.
