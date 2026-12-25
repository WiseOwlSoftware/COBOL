      *>--- conformance-case
      *> id: pb1154-close-multi-in-f3
      *> rules: [SR-14.9.6.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: pb1154-close-multi-in-f3-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.6.3 SR3: a CLOSE statement that specifies more than
      *> one file-name shall not be specified in imperative-statement-1
      *> of an exception-checking PERFORM. The control writes one CLOSE
      *> for each file. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1154g1.dat"
               ORGANIZATION LINE SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb1154g2.dat"
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           PERFORM
<<             CLOSE F1 F2
           WHEN EC-I-O
               DISPLAY "A"
           END-PERFORM.
           STOP RUN.
