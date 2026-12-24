      *>--- conformance-case
      *> id: suite14-merge-duplicates
      *> rules: [2002-FMT-14.8.23.1, 2014-FMT-14.9.23.1,
      *>    FMT-14.9.24.2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_merge_key_and_format_control
      *> source-format: fixed
      *>---
      *> The format of the MERGE statement (§2014:14.9.23.1,
      *> §2002:14.8.23.1, §2023:14.9.24.2) has no DUPLICATES phrase
      *> between the KEY phrase and the USING phrase; that phrase is of
      *> the SORT statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W0F3B231.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I1 ASSIGN TO "w14m1.dat".
           SELECT I2 ASSIGN TO "w14m2.dat".
           SELECT OU ASSIGN TO "w14m3.dat".
           SELECT SW ASSIGN TO "w14m4.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  I1.
       01  I1-R PIC X(4).
       FD  I2.
       01  I2-R PIC X(4).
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
           OPEN OUTPUT I1 I2
           MOVE "2551" TO I1-R
           WRITE I1-R
           MOVE "1662" TO I2-R
           WRITE I2-R
           MOVE "3442" TO I2-R
           WRITE I2-R
           CLOSE I1 I2
           MERGE SW
               ON ASCENDING KEY SW-K
<<             WITH DUPLICATES IN ORDER USING I1 I2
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
