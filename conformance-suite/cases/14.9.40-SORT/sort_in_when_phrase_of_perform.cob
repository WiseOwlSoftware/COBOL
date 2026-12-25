      *>--- conformance-case
      *> id: sort_in_when_phrase_of_perform
      *> rules: [SR-14.9.40.3-3]
      *> accept: {from: 2023}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR3 bars a file SORT from
      *> "imperative-statement-1 of an exception-checking PERFORM
      *> statement". The WHEN phrase is not its imperative-statement-1,
      *> so this SORT is legal: it runs when the exception condition is
      *> raised, and the records of F1 come back in the order of their
      *> keys. Fails if the whole exception-checking PERFORM statement
      *> is barred.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTWHEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SRTWHEN.srt".
           SELECT F1 ASSIGN TO "SRTWHEN1.dat".
           SELECT F2 ASSIGN TO "SRTWHEN2.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SR.
           05 SK PIC 9.
       FD  F1.
       01  R1 PIC X.
       FD  F2.
       01  R2 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "2" TO R1
           WRITE R1
           MOVE "1" TO R1
           WRITE R1
           CLOSE F1
           PERFORM
               RAISE EXCEPTION EC-USER-S
           WHEN EC-USER-S
               DISPLAY "WHEN"
               SORT SF ASCENDING KEY SK USING F1 GIVING F2
           END-PERFORM
           OPEN INPUT F2
           PERFORM 2 TIMES
               READ F2 AT END MOVE "0" TO R2 END-READ
               DISPLAY R2
           END-PERFORM
           CLOSE F2
           STOP RUN.
