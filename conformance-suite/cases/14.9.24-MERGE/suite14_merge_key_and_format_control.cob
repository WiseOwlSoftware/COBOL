      *>--- conformance-case
      *> id: suite14_merge_key_and_format_control
      *> rules: [2002-SR-14.8.23.2-4, 2014-SR-14.9.23.2-4,
      *>    SR-14.9.24.3-4, 2002-FMT-14.8.23.1, 2014-FMT-14.9.23.1,
      *>    FMT-14.9.24.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of suite14-merge-key-subscripted,
      *> suite14-merge-input-procedure and suite14-merge-duplicates.
      *> The MERGE has the KEY, USING and GIVING phrases of the format
      *> in §2014:14.9.23.1 (§2002:14.8.23.1, §2023:14.9.24.2), and its
      *> key is described in the record of SW with no OCCURS clause
      *> (§2014:14.9.23.2 SR4). The two files are merged into the order
      *> of the key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WD40D9A8.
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
               USING I1 I2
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
