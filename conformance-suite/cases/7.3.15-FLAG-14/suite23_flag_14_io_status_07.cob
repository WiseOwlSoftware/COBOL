      *>--- conformance-case
      *> id: suite23_flag_14_io_status_07
      *> rules: [GR-7.3.15.4-4, GR-7.3.15.4-5]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: suite23_flag_14_io_status_07_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 f): "I-O-STATUS-07. A reference to a data
      *> item specified in a FILE STATUS clause that specifies '07'
      *> shall be flagged."
      *> The relation compares the FILE STATUS item with "07". The OPEN
      *> of the new file is successful, so the status is not 07.
      *> The warning changes no result, so the output shows the program
      *> at work and the warning is judged beside it.
      *> Fails if the text is not flagged, or if a flag changes what
      *> the program does.
      *> The marked line is flagged. The control,
      *> suite23_flag_14_io_status_07_control, is the same program
      *> without the directive: its marked line draws no flag. Fails if
      *> the compiler reports no diagnostic at the marked line that it
      *> does not report for the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23F14F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S23F14F.dat"
               FILE STATUS IS W-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(5).
       WORKING-STORAGE SECTION.
       01 W-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
       >>FLAG-14 I-O-STATUS-07 ON
<<         IF W-FS = "07"
               DISPLAY "07"
           ELSE
               DISPLAY "NOT 07"
           END-IF
           CLOSE F1
           STOP RUN.
