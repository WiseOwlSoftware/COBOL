      *>--- conformance-case
      *> id: sequential-entry-without-the-optional-words-85
      *> rules: [1985-FMT-VII.2.3.2]
      *> accept: [85]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.3.2: in the file control entry of a sequential file
      *> the words TO, AREA, AREAS, CHARACTER, IS, MODE and FILE are not
      *> underlined, so each may be left out. The entry of FA leaves
      *> them all out, and ORGANIZATION IS, which stand in brackets,
      *> too. The entry of FB has AREA, CHARACTER and the IS of FILE
      *> STATUS, and leaves out TO, FILE and the IS of PADDING
      *> CHARACTER. Each file gives back its record with FILE STATUS 00.
      *> SUITE-RECORD-DELIMITER is an implementor-name
      *> (§1985:VII.2.8.2), and the records of FA are variable in
      *> length. Fails if one of the words is asked for.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85SQOW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN "R85SQOA.DAT"
               RESERVE 3
               SEQUENTIAL
               PADDING "*"
               RECORD DELIMITER SUITE-RECORD-DELIMITER
               ACCESS SEQUENTIAL
               STATUS ST-A.
           SELECT FB ASSIGN "R85SQOB.DAT"
               RESERVE 1 AREA
               PADDING CHARACTER PAD-C
               STATUS IS ST-B.
       DATA DIVISION.
       FILE SECTION.
       FD  FA RECORD IS VARYING IN SIZE FROM 1 TO 4 CHARACTERS.
       01  FA-R PIC X(4).
       FD  FB.
       01  FB-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  PAD-C PIC X VALUE "*".
       01  ST-A PIC XX VALUE "ZZ".
       01  ST-B PIC XX VALUE "ZZ".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT FA FB.
           MOVE "AAAA" TO FA-R.
           MOVE "BBBB" TO FB-R.
           WRITE FA-R.
           WRITE FB-R.
           CLOSE FA FB.
           MOVE "ZZ" TO ST-A.
           MOVE "ZZ" TO ST-B.
           OPEN INPUT FA FB.
           READ FA AT END DISPLAY "NO RECORD".
           READ FB AT END DISPLAY "NO RECORD".
           DISPLAY FA-R " " ST-A " " FB-R " " ST-B.
           CLOSE FA FB.
           STOP RUN.
