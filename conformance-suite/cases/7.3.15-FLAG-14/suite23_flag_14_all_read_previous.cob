      *>--- conformance-case
      *> id: suite23_flag_14_all_read_previous
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> requires: [A.3-39]
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_read_previous_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 a): "ALL. All of the options apply."
      *> ALL applies every option, here READ-PREVIOUS, GR4 h). The
      *> marked line is one that no other option flags.
      *> The warning changes no result.
      *> Fails if ALL leaves the option out. The control,
      *> suite23_flag_14_read_previous_control,
      *> is the same program without the directive: its marked line
      *> draws no flag.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14LH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S23F14LH.dat"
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
       >>FLAG-14 ALL ON
<<         READ F1 PREVIOUS RECORD AT END DISPLAY "END" END-READ
           DISPLAY F1-K
           READ F1 PREVIOUS RECORD AT END DISPLAY "END" END-READ
           DISPLAY F1-K
           CLOSE F1
           STOP RUN.
