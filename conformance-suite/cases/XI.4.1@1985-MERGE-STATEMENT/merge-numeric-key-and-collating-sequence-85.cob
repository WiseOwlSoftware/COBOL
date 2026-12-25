      *>--- conformance-case
      *> id: merge-numeric-key-and-collating-sequence-85
      *> rules: [1985-GR-XI.4.1.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.4 GR5: the collating sequence of the phrase, or the
      *> program collating sequence, applies to "the comparison of the
      *> nonnumeric key data items specified". The key is PIC 9, so it is
      *> compared by its value and not by a collating sequence. REVSEQ
      *> puts 3 before 2 before 1; it is the program collating sequence
      *> of the first MERGE, and the second one names it in its COLLATING
      *> SEQUENCE phrase. Each returns 1, 2, 3. A compiler that compares
      *> the characters of the key by REVSEQ returns 2 first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21NUM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REVSEQ.
       SPECIAL-NAMES.
           ALPHABET REVSEQ IS "3" "2" "1".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M21NUM1.DAT".
           SELECT F2 ASSIGN TO "M21NUM2.DAT".
           SELECT SF ASSIGN TO "M21NUM.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC 9.
       FD  F2.
       01  R2 PIC 9.
       SD  SF.
       01  S-R.
           05  S-K PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           MOVE 1 TO R1.
           WRITE R1.
           MOVE 3 TO R1.
           WRITE R1.
           MOVE 2 TO R2.
           WRITE R2.
           CLOSE F1 F2.
           DISPLAY "PROGRAM".
           MERGE SF ON ASCENDING KEY S-K
               USING F1 F2
               OUTPUT PROCEDURE IS SHOW-3.
           DISPLAY "PHRASE".
           MERGE SF ON ASCENDING KEY S-K
               COLLATING SEQUENCE IS REVSEQ
               USING F1 F2
               OUTPUT PROCEDURE IS SHOW-3.
           STOP RUN.
       SHOW-3.
           PERFORM 3 TIMES
               RETURN SF
                   AT END DISPLAY "EARLY END"
                   NOT AT END DISPLAY S-R
               END-RETURN
           END-PERFORM.
