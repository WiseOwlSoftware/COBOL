      *>--- conformance-case
      *> id: merge_giving_file_range_of_its_descriptions_85
      *> rules: [1985-SR-XI.4.1.3-11]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.3 SR11: the records of file-name-1 "must not be
      *> less than the smallest record nor greater than the largest
      *> record described for file-name-4".
      *> The RECORD clause of the GIVING file gives no size, so its
      *> record descriptions do: 6, 8 and 4 characters, neither the
      *> largest nor the smallest first. The records of the merge file
      *> have 4 to 8 characters, so the MERGE statement is legal.
      *> Fails if the first record description of file-name-4, or the
      *> last one, is taken for all of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGGRNG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGGRNG.TMP".
           SELECT F1 ASSIGN TO "MRGGRNG1.DAT".
           SELECT F2 ASSIGN TO "MRGGRNG2.DAT".
           SELECT FG ASSIGN TO "MRGGRNGG.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW
           RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01  SR.
           05  SK PIC 9(2).
           05  SX PIC X(6).
       FD  F1.
       01  R1 PIC X(6).
       FD  F2.
       01  R2 PIC X(6).
       FD  FG
           RECORD IS VARYING IN SIZE.
       01  RG PIC X(6).
       01  RG-L PIC X(8).
       01  RG-S PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING FG.
           DISPLAY "DONE".
           STOP RUN.
