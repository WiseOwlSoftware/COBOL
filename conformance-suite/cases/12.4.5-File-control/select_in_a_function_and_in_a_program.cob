      *>--- conformance-case
      *> id: select_in_a_function_and_in_a_program
      *> rules: [2014-SR-12.4.4.2-2, 2002-SR-12.3.4.2-2, SR-12.4.5.2-2,
      *>    2014-SR-12.4.4.2-3, 2002-SR-12.3.4.2-3, SR-12.4.5.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.2 SR2 and SR3 (§2014:12.4.4.2 and §2002:12.3.4.2
      *> the same): one SELECT clause for a file-name within a function
      *> or program, and a file description entry in its file section.
      *> A function and a program each select F and describe it; the two
      *> are different files, so the function's WRITE leaves the
      *> program's record.
      *> Fails if the second SELECT of the group is refused, or if the
      *> two files are one: the program then reads FUNC.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SELFUNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SELFUNC1.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(4).
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       FUNC-P.
           OPEN OUTPUT F
           MOVE "FUNC" TO F-R
           WRITE F-R
           CLOSE F
           OPEN INPUT F
           READ F AT END CONTINUE END-READ
           MOVE F-R TO R
           CLOSE F
           GOBACK.
       END FUNCTION SELFUNC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SELFUNC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SELFUNC2.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "PROG" TO F-R
           WRITE F-R
           CLOSE F
           MOVE FUNCTION SELFUNC TO W
           DISPLAY W
           OPEN INPUT F
           READ F AT END CONTINUE END-READ
           DISPLAY F-R
           CLOSE F
           STOP RUN.
       END PROGRAM SELMAIN.
