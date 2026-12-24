      *>--- conformance-case
      *> id: suite23_flag_14_read_previous_control
      *> rules: [GR-7.3.15.4-5]
      *> accept: {from: 2023}
      *> requires: [A.3-39]
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR5: "If the FLAG-14 directive is not
      *> specified, the default for all options is off." The control of
      *> suite23_flag_14_read_previous: the same program without the
      *> directive. That test fails when the marked line is flagged
      *> here too. Fails if the program is not accepted or prints
      *> another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14HC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S23F14HC.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS F1-K.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R.
          05 F1-K PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "01" TO F1-K
           WRITE F1-R INVALID KEY DISPLAY "WRITE 1" END-WRITE
           MOVE "02" TO F1-K
           WRITE F1-R INVALID KEY DISPLAY "WRITE 2" END-WRITE
           CLOSE F1
           OPEN INPUT F1
           MOVE "02" TO F1-K
           START F1 KEY IS EQUAL TO F1-K
               INVALID KEY DISPLAY "START"
           END-START
<<         READ F1 PREVIOUS RECORD AT END DISPLAY "END" END-READ
           DISPLAY F1-K
           READ F1 PREVIOUS RECORD AT END DISPLAY "END" END-READ
           DISPLAY F1-K
           CLOSE F1
           STOP RUN.
