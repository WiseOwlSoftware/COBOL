      *>--- conformance-case
      *> id: sort-merge-using-below-a-later-larger-record-85-at-2002
      *> rules: [2002-SR-14.8.36.2-5, 2014-SR-14.9.36.2-5,
      *>    SR-14.9.40.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.3 SR3 and §1985:XI.4.4.3 SR3: the records of the
      *> USING files must not be greater (larger) than "the largest record
      *> described for file-name-1". The sort-merge file has records of
      *> 4, 8 and 6 characters, in this order, and the USING files records
      *> of 7: more than the first and the last description, less than the
      *> largest, and not less than the smallest. Both statements are
      *> legal and return the records in the order of their keys. A
      *> compiler that takes the first or the last record description for
      *> the largest refuses them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21LRG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M21LRG1.DAT".
           SELECT F2 ASSIGN TO "M21LRG2.DAT".
           SELECT SF ASSIGN TO "M21LRG.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(7).
       FD  F2.
       01  R2 PIC X(7).
       SD  SF.
       01  S-A.
           05  S-K PIC X.
           05  S-V PIC X(3).
       01  S-B PIC X(8).
       01  S-C PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           MOVE "B222222" TO R1.
           WRITE R1.
           MOVE "D444444" TO R1.
           WRITE R1.
           MOVE "A111111" TO R2.
           WRITE R2.
           MOVE "C333333" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           DISPLAY "MERGE".
           MERGE SF ON ASCENDING KEY S-K
               USING F1 F2
               OUTPUT PROCEDURE IS SHOW-4.
           DISPLAY "SORT".
           SORT SF ON DESCENDING KEY S-K
               USING F1 F2
               OUTPUT PROCEDURE IS SHOW-4.
           STOP RUN.
       SHOW-4.
           PERFORM 4 TIMES
               RETURN SF
                   AT END DISPLAY "EARLY END"
                   NOT AT END DISPLAY S-B (1:7)
               END-RETURN
           END-PERFORM.
