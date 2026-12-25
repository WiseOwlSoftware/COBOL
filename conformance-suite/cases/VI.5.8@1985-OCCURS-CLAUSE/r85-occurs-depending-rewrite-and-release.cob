      *>--- conformance-case
      *> id: r85-occurs-depending-rewrite-and-release
      *> rules: [1985-GR-VI.5.8.4-5]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.4 GR5: "If format 2 is specified in a record
      *> description entry and the associated file description or
      *> sort-merge description entry contains the VARYING phrase of the
      *> RECORD clause, the records are variable length. If the
      *> DEPENDING ON phrase of the RECORD clause is not specified, the
      *> content of the data item referenced by data-name-1 of the
      *> OCCURS clause must be set to the number of occurrences to be
      *> written before the execution of any RELEASE, REWRITE, or WRITE
      *> statement."
      *> A record is one digit and as many characters as it says. The
      *> relative file is written with 1 and 3 occurrences; the second
      *> record is rewritten with 5 (§1985:VIII.4.6.4 GR3: the size "may
      *> or may not be equal to the number of character positions in the
      *> record being replaced"). The records of the sort file are
      *> released with 4, 1 and 2 occurrences and sorted by the digit.
      *> Each file is read through an entry whose DEPENDING ON phrase
      *> shows the length of the record read (§1985:VII.3.8.4 GR11): 2
      *> and 6, then 2, 3 and 5.
      *> Records of one fixed length would give 7; a REWRITE of the
      *> length read, 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85ODRR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-OUT ASSIGN TO "p85odrr1.dat"
               ORGANIZATION IS RELATIVE.
           SELECT F-IN ASSIGN TO "p85odrr1.dat"
               ORGANIZATION IS RELATIVE.
           SELECT S-FILE ASSIGN TO "p85odrrs.tmp".
           SELECT G-OUT ASSIGN TO "p85odrr2.dat".
           SELECT G-IN ASSIGN TO "p85odrr2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F-OUT
           RECORD IS VARYING IN SIZE FROM 2 TO 7 CHARACTERS.
       01  O-REC.
           05  O-N PIC 9.
           05  O-C PIC X OCCURS 1 TO 6 TIMES DEPENDING ON O-N.
       FD  F-IN
           RECORD IS VARYING IN SIZE FROM 2 TO 7 CHARACTERS
               DEPENDING ON R-LEN.
       01  I-REC PIC X(7).
       SD  S-FILE
           RECORD IS VARYING IN SIZE FROM 2 TO 7 CHARACTERS.
       01  S-REC.
           05  S-N PIC 9.
           05  S-C PIC X OCCURS 1 TO 6 TIMES DEPENDING ON S-N.
       FD  G-OUT
           RECORD IS VARYING IN SIZE FROM 2 TO 7 CHARACTERS.
       01  G-REC-LEAST PIC X(2).
       01  G-REC-MOST PIC X(7).
       FD  G-IN
           RECORD IS VARYING IN SIZE FROM 2 TO 7 CHARACTERS
               DEPENDING ON R-LEN.
       01  J-REC PIC X(7).
       WORKING-STORAGE SECTION.
       01  R-LEN PIC 9.
       01  R-LEN-E PIC X.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       P1.
           OPEN OUTPUT F-OUT.
           MOVE 1 TO O-N.
           MOVE "A" TO O-C (1).
           WRITE O-REC INVALID KEY DISPLAY "INVALID KEY".
           MOVE 3 TO O-N.
           MOVE "B" TO O-C (1) O-C (2) O-C (3).
           WRITE O-REC INVALID KEY DISPLAY "INVALID KEY".
           CLOSE F-OUT.
           OPEN I-O F-OUT.
           READ F-OUT AT END DISPLAY "AT END".
           READ F-OUT AT END DISPLAY "AT END".
           MOVE 5 TO O-N.
           MOVE "V" TO O-C (1).
           MOVE "W" TO O-C (2).
           MOVE "X" TO O-C (3).
           MOVE "Y" TO O-C (4).
           MOVE "Z" TO O-C (5).
           REWRITE O-REC.
           CLOSE F-OUT.
           OPEN INPUT F-IN.
           PERFORM READ-REWRITTEN 2 TIMES.
           CLOSE F-IN.
           SORT S-FILE ON ASCENDING KEY S-N
               INPUT PROCEDURE IS RELEASE-S
               GIVING G-OUT.
           OPEN INPUT G-IN.
           PERFORM READ-SORTED 3 TIMES.
           CLOSE G-IN.
           STOP RUN.
       READ-REWRITTEN.
           READ F-IN AT END DISPLAY "AT END".
           MOVE R-LEN TO R-LEN-E.
           DISPLAY R-LEN-E " " I-REC (1:R-LEN).
       READ-SORTED.
           READ G-IN AT END DISPLAY "AT END".
           MOVE R-LEN TO R-LEN-E.
           DISPLAY R-LEN-E " " J-REC (1:R-LEN).
       RELEASE-S SECTION.
       R1.
           MOVE 4 TO S-N.
           MOVE "D" TO S-C (1) S-C (2) S-C (3) S-C (4).
           RELEASE S-REC.
           MOVE 1 TO S-N.
           MOVE "E" TO S-C (1).
           RELEASE S-REC.
           MOVE 2 TO S-N.
           MOVE "F" TO S-C (1) S-C (2).
           RELEASE S-REC.
