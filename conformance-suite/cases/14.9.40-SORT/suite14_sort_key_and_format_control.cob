      *>--- conformance-case
      *> id: suite14_sort_key_and_format_control
      *> rules: [2002-SR-14.8.36.2-6, 2014-SR-14.9.36.2-6,
      *>    SR-14.9.40.3-6, 2002-FMT-14.8.36.1, 2014-FMT-14.9.36.1,
      *>    FMT-14.9.40.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of suite14-sort-key-subscripted and
      *> suite14-sort-output-procedure-and-giving. The SORT has the
      *> KEY, USING and GIVING phrases of format 1 in §2014:14.9.36.1
      *> (§2002:14.8.36.1, §2023:14.9.40.2), and its key is described
      *> in the record of SW with no OCCURS clause (§2014:14.9.36.2
      *> SR6). The records are written in the order of the key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W075B5F0.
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
               GIVING OU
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
