      *>--- conformance-case
      *> id: suite14-sort-output-procedure-and-giving
      *> rules: [2002-FMT-14.8.36.1, 2014-FMT-14.9.36.1,
      *>    FMT-14.9.40.2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_sort_key_and_format_control
      *> source-format: fixed
      *>---
      *> Format 1 of the SORT statement (§2014:14.9.36.1,
      *> §2002:14.8.36.1, §2023:14.9.40.2) has the OUTPUT PROCEDURE
      *> phrase and the GIVING phrase as alternatives: one of them is
      *> written, not both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W4702253.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I1 ASSIGN TO "w14s1.dat".
           SELECT OU ASSIGN TO "w14s2.dat".
           SELECT SW ASSIGN TO "w14s3.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  I1.
       01  I1-R PIC X(4).
       FD  OU.
       01  OU-R PIC X(4).
       SD  SW.
       01  SW-R.
           02  SW-K PIC 9.
           02  SW-T PIC 9 OCCURS 2 TIMES.
           02  SW-V PIC X.
       WORKING-STORAGE SECTION.
       01  AT-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT I1
           MOVE "2551" TO I1-R
           WRITE I1-R
           MOVE "1662" TO I1-R
           WRITE I1-R
           MOVE "3442" TO I1-R
           WRITE I1-R
           CLOSE I1
           SORT SW
               ON ASCENDING KEY SW-K
               USING I1
<<             OUTPUT PROCEDURE IS FEED-P GIVING OU
           OPEN INPUT OU
           PERFORM UNTIL AT-END = "Y"
               READ OU
                   AT END MOVE "Y" TO AT-END
                   NOT AT END DISPLAY OU-R
               END-READ
           END-PERFORM
           CLOSE OU
           STOP RUN.
       FEED-P.
           DISPLAY "FEED".
