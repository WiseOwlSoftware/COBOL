      *>--- conformance-case
      *> id: suite14_merge_giving_open_terminates
      *> rules: [2002-GR-14.8.23.3-12, 2014-GR-14.9.23.3-12,
      *>    GR-14.9.24.4-12]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.23.3 GR12: "If the file is in an open mode, the
      *> EC-SORT-MERGE-FILE-OPEN exception condition is set to exist
      *> and the execution of the MERGE statement terminates."
      *> OU is open for output when the MERGE begins, and holds the one
      *> record KEPT. The declarative takes the exception condition and
      *> resumes after the MERGE; OU still holds KEPT alone, so no
      *> merged record reached it. The condition is fatal: what follows
      *> where it is not checked is the implementor's
      *> (§2014:14.6.12.1.2 item 5), and no portable test shows it.
       >>TURN EC-SORT-MERGE-FILE-OPEN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W9D2C607.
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
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-FILE-OPEN.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT I1 I2
           MOVE "2551" TO I1-R
           WRITE I1-R
           MOVE "1662" TO I2-R
           WRITE I2-R
           MOVE "3442" TO I2-R
           WRITE I2-R
           CLOSE I1 I2
           OPEN OUTPUT OU
           MOVE "KEPT" TO OU-R
           WRITE OU-R
           MERGE SW ON ASCENDING KEY SW-K
               USING I1 I2
               GIVING OU
           CLOSE OU
           OPEN INPUT OU
           PERFORM UNTIL AT-END = "Y"
               READ OU
                   AT END MOVE "Y" TO AT-END
                   NOT AT END DISPLAY OU-R
               END-READ
           END-PERFORM
           CLOSE OU
           STOP RUN.
