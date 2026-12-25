      *>--- conformance-case
      *> id: sort_giving_file_range_of_its_descriptions
      *> rules: [SR-14.9.40.3-11, 2014-SR-14.9.36.2-11,
      *>    2002-SR-14.8.36.2-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR11 (§2014:14.9.36.2 SR11, §2002:14.8.36.2
      *> SR11): file-name-1 "shall describe neither records smaller than
      *> the smallest record nor larger than the largest record
      *> described for file-name-3".
      *> The RECORD clause of the GIVING file gives no size, so its
      *> record descriptions do: 6, 8 and 4 characters, neither the
      *> largest nor the smallest first. The records of the sort file
      *> have 4 to 8 characters, so the SORT statement is legal.
      *> Fails if the first record description of file-name-3, or the
      *> last one, is taken for all of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTGRNG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SRTGRNG.TMP".
           SELECT F1 ASSIGN TO "SRTGRNG.IN".
           SELECT F2 ASSIGN TO "SRTGRNG.OUT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW
           RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01  SR.
           05 SK PIC 9(2).
           05 SX PIC X(6).
       FD  F1.
       01  R1 PIC 9(6).
       FD  F2
           RECORD IS VARYING IN SIZE.
       01  R2 PIC X(6).
       01  R2-L PIC X(8).
       01  R2-S PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE ZERO TO R1.
           WRITE R1.
           CLOSE F1.
           SORT SW ASCENDING KEY SK USING F1 GIVING F2.
           DISPLAY "DONE".
           STOP RUN.
