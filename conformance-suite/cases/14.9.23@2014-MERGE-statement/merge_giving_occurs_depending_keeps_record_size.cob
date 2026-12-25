      *>--- conformance-case
      *> id: merge_giving_occurs_depending_keeps_record_size
      *> rules: [2002-GR-14.8.23.3-12, 2014-GR-14.9.23.3-12,
      *>    GR-14.9.24.4-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.23.3 GR12 b (§2002:14.8.23.3 GR12 b, §2023:14.9.24.4
      *> GR12 b): "the size of any record written to file-name-4 is the
      *> size of that record when it was read from file-name-1,
      *> regardless of the content of the data item referenced by the
      *> DEPENDING ON phrase of either a RECORD IS VARYING clause or an
      *> OCCURS clause specified in the file description entry for
      *> file-name-4".
      *> The records of OU have an OCCURS clause that depends on W-N, an
      *> item outside the record. W-N is 3 through the MERGE, which is a
      *> size of 4. The merged records have 2, 5 and 6 characters. CK
      *> reads the file OU has written, and L3 holds the size of each
      *> record read.
      *> A compiler that takes the size from W-N writes records of 4
      *> characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CMGO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I1 ASSIGN TO "R7CMGO1.DAT".
           SELECT I2 ASSIGN TO "R7CMGO2.DAT".
           SELECT OU ASSIGN TO "R7CMGO3.DAT".
           SELECT CK ASSIGN TO "R7CMGO3.DAT".
           SELECT SW ASSIGN TO "R7CMGO4.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  I1 RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON L1.
       01  I1-R PIC X(6).
       FD  I2 RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON L1.
       01  I2-R PIC X(6).
       FD  OU RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
       01  OU-R.
           02  OU-K PIC 9.
           02  OU-T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON W-N.
       FD  CK RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON L3.
       01  CK-R PIC X(6).
       SD  SW RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
       01  SW-R.
           02  SW-K PIC 9.
           02  FILLER PIC X(5).
       WORKING-STORAGE SECTION.
       01  L1 PIC 99.
       01  L3 PIC 99.
       01  W-N PIC 9 VALUE 3.
       01  L-E PIC Z9.
       01  AT-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT I1 I2
           MOVE "2BCDE" TO I1-R
           MOVE 5 TO L1
           WRITE I1-R
           MOVE "1B" TO I2-R
           MOVE 2 TO L1
           WRITE I2-R
           MOVE "3BCDEF" TO I2-R
           MOVE 6 TO L1
           WRITE I2-R
           CLOSE I1 I2
           MERGE SW ON ASCENDING KEY SW-K
               USING I1 I2
               GIVING OU
           OPEN INPUT CK
           PERFORM UNTIL AT-END = "Y"
               READ CK
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       MOVE L3 TO L-E
                       IF L3 > 1 AND L3 < 7
                           DISPLAY L-E " " CK-R (1:L3)
                       ELSE
                           DISPLAY L-E
                       END-IF
               END-READ
           END-PERFORM
           CLOSE CK
           STOP RUN.
