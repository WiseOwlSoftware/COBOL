      *>--- conformance-case
      *> id: suite14_sort_giving_keeps_record_size
      *> rules: [2002-GR-14.8.36.3-14, 2014-GR-14.9.36.3-15,
      *>    GR-14.9.40.4-15, 2002-GR-14.8.36.3-11, GR-14.9.40.4-12,
      *>    GR-14.9.40.4-16, 2014-GR-14.9.36.3-16,
      *>    2002-GR-14.8.36.3-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.3 GR15 b: "If the file referenced by file-name-3
      *> is described with variable-length records, the size of any
      *> record written to file-name-3 is the size of that record when
      *> it was read from file-name-1, regardless of the content of the
      *> data item referenced by the DEPENDING ON phrase of either a
      *> RECORD IS VARYING clause or an OCCURS clause specified in the
      *> file description entry for file-name-3."
      *> The sorted records have 2, 5 and 8 characters. L3, the item of
      *> the DEPENDING ON phrase of OU, holds 7 when the SORT begins;
      *> no record is written with 7 characters. READ then sets L3 to
      *> the size of each record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WCCA3F4A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I1 ASSIGN TO "w14v1.dat".
           SELECT I2 ASSIGN TO "w14v2.dat".
           SELECT OU ASSIGN TO "w14v3.dat".
           SELECT OU2 ASSIGN TO "w14v5.dat".
           SELECT SW ASSIGN TO "w14v4.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  I1 RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS
           DEPENDING ON L1.
       01  I1-R PIC X(8).
       FD  I2 RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS
           DEPENDING ON L2.
       01  I2-R PIC X(8).
       FD  OU RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS
           DEPENDING ON L3.
       01  OU-R PIC X(8).
       FD  OU2 RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS
           DEPENDING ON L4.
       01  OU2-R PIC X(8).
       SD  SW RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS.
       01  SW-R.
           02  SW-K PIC 9.
           02  FILLER PIC X(7).
       WORKING-STORAGE SECTION.
       01  L1 PIC 99.
       01  L2 PIC 99.
       01  L3 PIC 99.
       01  L4 PIC 99.
       01  L-E PIC Z9.
       01  AT-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT I1 I2
           MOVE "2BCDE" TO I1-R
           MOVE 5 TO L1
           WRITE I1-R
           MOVE "1B" TO I2-R
           MOVE 2 TO L2
           WRITE I2-R
           MOVE "3BCDEFGH" TO I2-R
           MOVE 8 TO L2
           WRITE I2-R
           CLOSE I1 I2
           MOVE 7 TO L3
           SORT SW ON ASCENDING KEY SW-K
               USING I1 I2
               GIVING OU OU2
           OPEN INPUT OU
           PERFORM UNTIL AT-END = "Y"
               READ OU
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       MOVE L3 TO L-E
                       IF L3 = 2 DISPLAY L-E " " OU-R (1:2)
                       END-IF
                       IF L3 = 5 DISPLAY L-E " " OU-R (1:5)
                       END-IF
                       IF L3 = 8 DISPLAY L-E " " OU-R
                       END-IF
                       IF L3 = 7 DISPLAY L-E
                       END-IF
               END-READ
           END-PERFORM
           CLOSE OU
           MOVE "N" TO AT-END
           OPEN INPUT OU2
           PERFORM UNTIL AT-END = "Y"
               READ OU2
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       MOVE L4 TO L-E
                       DISPLAY "SECOND FILE " L-E " " OU2-R (1:2)
               END-READ
           END-PERFORM
           CLOSE OU2
           STOP RUN.
