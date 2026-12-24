      *>--- conformance-case
      *> id: suite23_flag_14_read_previous
      *> rules: [GR-7.3.15.4-4, GR-7.3.15.4-5]
      *> accept: {from: 2023}
      *> requires: [A.3-39]
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_read_previous_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 h): "READ-PREVIOUS. A READ PREVIOUS
      *> statement shall be flagged."
      *> Two records are written in key order. The READ PREVIOUS after
      *> the START at the second reads the second, and the next one the
      *> first.
      *> The warning changes no result, so the output shows the program
      *> at work and the warning is judged beside it.
      *> Fails if the text is not flagged, or if a flag changes what
      *> the program does.
      *> The marked line is flagged. The control,
      *> suite23_flag_14_read_previous_control, is the same program
      *> without the directive: its marked line draws no flag. Fails if
      *> the compiler reports no diagnostic at the marked line that it
      *> does not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S23F14H.dat"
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
       >>FLAG-14 READ-PREVIOUS ON
<<         READ F1 PREVIOUS RECORD AT END DISPLAY "END" END-READ
           DISPLAY F1-K
           READ F1 PREVIOUS RECORD AT END DISPLAY "END" END-READ
           DISPLAY F1-K
           CLOSE F1
           STOP RUN.
