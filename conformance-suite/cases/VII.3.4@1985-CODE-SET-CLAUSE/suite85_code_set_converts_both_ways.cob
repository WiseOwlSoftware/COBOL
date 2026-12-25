      *>--- conformance-case
      *> id: suite85_code_set_converts_both_ways
      *> rules: [1985-GR-VII.3.4.4-1, 1985-GR-VI.4.5.4-4]
      *> accept: [85]
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.4.4 GR1: with the CODE-SET clause "the character
      *> set used to represent the data on the external media is the
      *> one referenced by alphabet-name-1", and the clause "specifies
      *> the algorithm for converting the character set on the external
      *> media from/to the native character set during the execution of
      *> an input or output operation".
      *> OTHER-SET represents each of A, B, 1 and 2 by another
      *> character code than the native set (the harness promises it).
      *> C writes AB12BA under the clause. PLAIN has no clause and
      *> reads the medium as it is: no character has its native code,
      *> and equal characters have equal codes. C reads the record and
      *> gives the native characters back.
      *> Fails if the output or the input is not converted.
      *> PLAIN opens a file made under another code set; the program
      *> assumes that OPEN does not validate the code set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85CSB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET OTHER-SET IS SUITE-CODE-NAME.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT C ASSIGN TO "s85csb.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT PLAIN ASSIGN TO "s85csb.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  C CODE-SET IS OTHER-SET.
       01  C-REC PIC X(6).
       FD  PLAIN.
       01  P-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT C.
           MOVE "AB12BA" TO C-REC.
           WRITE C-REC.
           CLOSE C.
           OPEN INPUT PLAIN.
           READ PLAIN AT END DISPLAY "NO RECORD".
           IF P-REC (1:1) = "A" OR P-REC (2:1) = "B"
               OR P-REC (3:1) = "1" OR P-REC (4:1) = "2"
               DISPLAY "THE MEDIUM HAS NATIVE CODES"
           ELSE
               DISPLAY "THE MEDIUM HAS NO NATIVE CODE".
           IF P-REC (1:1) = P-REC (6:1) AND P-REC (2:1) = P-REC (5:1)
               AND P-REC (1:1) NOT = P-REC (2:1)
               DISPLAY "ONE CODE FOR ONE CHARACTER"
           ELSE
               DISPLAY "CODES MIXED".
           CLOSE PLAIN.
           OPEN INPUT C.
           MOVE SPACES TO C-REC.
           READ C AT END DISPLAY "NO RECORD".
           DISPLAY "READ BACK " C-REC.
           CLOSE C.
           STOP RUN.
