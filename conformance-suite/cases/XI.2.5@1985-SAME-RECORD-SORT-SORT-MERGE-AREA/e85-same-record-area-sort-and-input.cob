      *>--- conformance-case
      *> id: e85-same-record-area-sort-and-input
      *> rules: [1985-GR-XI.2.5.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.4 GR1: "A logical record in the SAME RECORD AREA
      *> is considered as a logical record of each file open in the
      *> output mode whose file-name appears in this SAME RECORD AREA
      *> clause and of the most recently read file open in the input
      *> mode". It "is equivalent to an implicit redefinition of the
      *> area". The input procedure of the SORT reads F and refers only
      *> to the record of the sort file: it holds the characters of the
      *> record just read, before the RELEASE and in it. A compiler
      *> that gives the sort file an area of its own shows neither.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "E85A07W.DAT".
           SELECT F ASSIGN TO "E85A07.DAT".
       I-O-CONTROL.
           SAME RECORD AREA FOR SF F.
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  S-R.
           05 S-K PIC X.
           05 S-V PIC X(3).
       FD  F.
       01  F-R PIC X(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F.
           MOVE "2TWO" TO F-R.
           WRITE F-R.
           MOVE "1ONE" TO F-R.
           WRITE F-R.
           CLOSE F.
           SORT SF ON ASCENDING KEY S-K
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S.
           STOP RUN.
       IN-S SECTION.
       I1.
           OPEN INPUT F.
           PERFORM I2 2 TIMES.
           CLOSE F.
           GO TO I3.
       I2.
           READ F AT END DISPLAY "EARLY END".
           DISPLAY "SORT RECORD " S-K "/" S-V.
           RELEASE S-R.
       I3.
           EXIT.
       OUT-S SECTION.
       O1.
           RETURN SF AT END GO TO O2.
           DISPLAY "SORTED " S-R.
           GO TO O1.
       O2.
           EXIT.
