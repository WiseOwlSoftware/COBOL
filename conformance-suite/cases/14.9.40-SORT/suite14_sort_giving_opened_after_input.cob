      *>--- conformance-case
      *> id: suite14_sort_giving_opened_after_input
      *> rules: [2002-GR-14.8.36.3-14, 2014-GR-14.9.36.3-15,
      *>    GR-14.9.40.4-15, 1985-GR-XI.4.4.4-12, 1985-GR-XI.1.1-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.3 GR15 a (§2002:14.8.36.3 GR14, §2023:14.9.40.4
      *> GR15, §1985:XI.4.4.4 GR12 a): the initiation of file-name-3 is as an OPEN OUTPUT, and
      *> "This initiation is performed after the execution of any input
      *> procedure."
      *> OU holds the two records 3old and 1old. The input procedure
      *> opens OU for input, releases each of them and closes it; then
      *> the implicit OPEN OUTPUT empties OU and the sorted records are
      *> written to it. With the initiation before the input procedure
      *> OU would be open there, or empty.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1706E8E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OU ASSIGN TO "w14g1.dat" FILE STATUS IS FS.
           SELECT SW ASSIGN TO "w14g2.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  OU.
       01  OU-R PIC X(4).
       SD  SW.
       01  SW-R.
           02  SW-K PIC 9.
           02  FILLER PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  AT-END PIC X.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT OU
           MOVE "3old" TO OU-R
           WRITE OU-R
           MOVE "1old" TO OU-R
           WRITE OU-R
           CLOSE OU
           SORT SW ON ASCENDING KEY SW-K
               INPUT PROCEDURE IS IN-S
               GIVING OU
           MOVE "N" TO AT-END
           OPEN INPUT OU
           PERFORM UNTIL AT-END = "Y"
               READ OU
                   AT END MOVE "Y" TO AT-END
                   NOT AT END DISPLAY OU-R
               END-READ
           END-PERFORM
           CLOSE OU
           STOP RUN.
       IN-S SECTION.
       IN-P.
           MOVE "N" TO AT-END
           OPEN INPUT OU
           DISPLAY "OPEN IN INPUT PROCEDURE " FS
           PERFORM UNTIL AT-END = "Y"
               READ OU
                   AT END MOVE "Y" TO AT-END
                   NOT AT END RELEASE SW-R FROM OU-R
               END-READ
           END-PERFORM
           MOVE "2new" TO SW-R
           RELEASE SW-R
           CLOSE OU.
