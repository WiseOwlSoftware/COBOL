      *>--- conformance-case
      *> id: flag_14_status_07_of_the_status_item
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> flag: {kind: directive, at: {from: 2023}}
      *> control: flag_14_status_07_of_the_status_item_control
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 f: "A reference to a data item specified in
      *> a FILE STATUS clause that specifies '07' shall be flagged." The
      *> FILE STATUS item is compared with '07'. In the control, an item
      *> that no FILE STATUS clause names is compared with it.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every comparison
      *> with '07'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103F4V.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M103F4V.dat"
               FILE STATUS IS W-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(2).
       WORKING-STORAGE SECTION.
       01 W-FS PIC XX.
       01 W-X PIC XX VALUE "07".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
       >>FLAG-14 I-O-STATUS-07 ON
<<         IF W-FS = "07"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           CLOSE F1
           STOP RUN.
