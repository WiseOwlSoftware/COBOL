      *>--- conformance-case
      *> id: native_arithmetic_with_and_without_the_clause
      *> rules: [GR-8.8.1.3-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.1.3: "Native arithmetic is in effect when the
      *> ARITHMETIC IS NATIVE clause is specified in the OPTIONS
      *> paragraph or no ARITHMETIC clause is specified." Its method is
      *> the implementor's, so the quotients and the power are not
      *> shown. But the two programs differ only in the clause and have
      *> the same operands, so they use the same method and their
      *> results are the same, digit for digit. (3 + 7) * 7 - 1 = 69 is
      *> shown.
      *> Fails if a program without the clause uses another method than
      *> one with NATIVE and the two methods differ for these operands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RA.
           05  FILLER PIC X(87).
           05  RA5 PIC 9(4).
       01  RB.
           05  FILLER PIC X(87).
           05  RB5 PIC 9(4).
       01  E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "0" TO RA RB
           CALL "C8BNATN" USING RA
           CALL "C8BNATC" USING RB
           IF RA = RB DISPLAY "THE SAME RESULTS"
           ELSE DISPLAY "OTHER RESULTS" END-IF
           MOVE RA5 TO E
           DISPLAY E
           MOVE RB5 TO E
           DISPLAY E
           STOP RUN.
       END PROGRAM C8BNAT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BNATN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 3.
       01  C PIC 9 VALUE 7.
       LINKAGE SECTION.
       01  R.
           05  R1 PIC 9V9(30).
           05  R2 PIC 9V9(30).
           05  R3 PIC 9(4)V9(20).
           05  R4 PIC X.
           05  R5 PIC 9(4).
       PROCEDURE DIVISION USING R.
       MAIN-P.
           COMPUTE R1 = A / B * B
           COMPUTE R2 = A / C + B / C
           COMPUTE R3 = B ** 1.5 * C
           IF A / B * B = A MOVE "=" TO R4
           ELSE MOVE "#" TO R4 END-IF
           COMPUTE R5 = (B + C) * C - A
           GOBACK.
       END PROGRAM C8BNATN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BNATC.
       OPTIONS.
           ARITHMETIC IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 3.
       01  C PIC 9 VALUE 7.
       LINKAGE SECTION.
       01  R.
           05  R1 PIC 9V9(30).
           05  R2 PIC 9V9(30).
           05  R3 PIC 9(4)V9(20).
           05  R4 PIC X.
           05  R5 PIC 9(4).
       PROCEDURE DIVISION USING R.
       MAIN-P.
           COMPUTE R1 = A / B * B
           COMPUTE R2 = A / C + B / C
           COMPUTE R3 = B ** 1.5 * C
           IF A / B * B = A MOVE "=" TO R4
           ELSE MOVE "#" TO R4 END-IF
           COMPUTE R5 = (B + C) * C - A
           GOBACK.
       END PROGRAM C8BNATC.
