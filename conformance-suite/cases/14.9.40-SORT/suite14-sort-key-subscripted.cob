      *>--- conformance-case
      *> id: suite14-sort-key-subscripted
      *> rules: [2002-SR-14.8.36.2-6, 2014-SR-14.9.36.2-6,
      *>    SR-14.9.40.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_sort_key_and_format_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.2 SR6 b: "Key data items shall not be
      *> subscripted." The marked key is.
      *> The item is described with an OCCURS clause, so f of the same
      *> rule refuses the program as well, and in the other editions f
      *> alone does (§2002:14.8.36.2 SR6, §2023:14.9.40.3 SR6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W8559419.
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
<<             ON ASCENDING KEY SW-T (1)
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
