      *>--- conformance-case
      *> id: open_extend_relative_after_the_highest_number
      *> rules: [1985-GR-VIII.4.4.4-11, 2002-GR-14.8.26.3-13,
      *>    2014-GR-14.9.26.3-13, GR-14.9.27.4-15]
      *> accept: {from: 85}
      *> requires: [A.3-31, A.3-32, A.3-34]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.4.4 GR11: "When the EXTEND phrase is specified,
      *> the OPEN statement positions the file immediately after the
      *> last logical record for that file. The last logical record for
      *> a relative file is the currently existing record with the
      *> highest relative record number." (§2023:14.9.27.4 GR15,
      *> §2014:14.9.26.3 GR13, §2002:14.8.26.3 GR13 the same.) FR writes
      *> the records 2 and 5 alone. FX is a second file-name of the same
      *> file, in the sequential access mode. The highest number is 5
      *> and there are two records, so the records written after OPEN
      *> EXTEND get 6 and 7. A compiler that positions the file after
      *> the count of its records gives 3 and 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609REX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "m609rex.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK1.
           SELECT FX ASSIGN TO "m609rex.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK2.
       DATA DIVISION.
       FILE SECTION.
       FD  FR.
       01  R-REC PIC X(4).
       FD  FX.
       01  X-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK1 PIC 9(3).
       01  RK2 PIC 9(3).
       01  RK-E PIC ZZ9.
       01  AT-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FR.
           MOVE 2 TO RK1.
           MOVE "REC2" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "NOT WRITTEN".
           MOVE 5 TO RK1.
           MOVE "REC5" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE FR.
           OPEN EXTEND FX.
           MOVE "NEWA" TO X-REC.
           WRITE X-REC INVALID KEY DISPLAY "NOT WRITTEN".
           MOVE RK2 TO RK-E.
           DISPLAY "NEWA AT " RK-E.
           MOVE "NEWB" TO X-REC.
           WRITE X-REC INVALID KEY DISPLAY "NOT WRITTEN".
           MOVE RK2 TO RK-E.
           DISPLAY "NEWB AT " RK-E.
           CLOSE FX.
           OPEN INPUT FX.
           PERFORM READ-P UNTIL AT-END = "Y".
           CLOSE FX.
           STOP RUN.
       READ-P.
           READ FX AT END MOVE "Y" TO AT-END.
           IF AT-END = "N"
               MOVE RK2 TO RK-E
               DISPLAY RK-E " " X-REC.
