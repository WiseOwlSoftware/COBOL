      *>--- conformance-case
      *> id: sort-giving-locked-file-use-85
      *> rules: [1985-GR-XI.4.4.4-12]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.4 GR12: the GIVING file is initiated "as if an
      *> OPEN statement with the OUTPUT phrase had been executed", and
      *> "These implicit functions are performed such that any
      *> associated USE AFTER EXCEPTION/ERROR procedures are executed".
      *> L was closed WITH LOCK, so the implicit OPEN is unsuccessful:
      *> "A permanent error exists because an OPEN statement is
      *> attempted on a file previously closed with lock"
      *> (§1985:VII.1.3.5), and the first character of the I-O status
      *> is 3. The USE procedure of L is executed and ends the run, so
      *> what the implementor does after a critical status decides
      *> nothing. A compiler that executes USE procedures for the
      *> implicit WRITE alone, or ends the SORT without one, does not
      *> show USE L 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGLOCK85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "SGLOCK85.DAT"
               FILE STATUS IS ST.
           SELECT SF ASSIGN TO "SGLOCK8W.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  L.
       01  L-R PIC X(4).
       SD  SF.
       01  S-R.
           05  S-K PIC 9.
           05  FILLER PIC X(3).
       WORKING-STORAGE SECTION.
       01  ST PIC XX VALUE "NO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L.
       D1-P.
           DISPLAY "USE L " ST (1:1).
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT L.
           CLOSE L WITH LOCK.
           DISPLAY "BEFORE SORT".
           SORT SF ON ASCENDING KEY S-K
               INPUT PROCEDURE IS FEED
               GIVING L.
           DISPLAY "AFTER SORT".
           STOP RUN.
       FEED SECTION.
       FEED-P.
           MOVE "2NEW" TO S-R.
           RELEASE S-R.
           MOVE "1NEW" TO S-R.
           RELEASE S-R.
