      *>--- conformance-case
      *> id: flag_14_status_04_of_the_status_item_control
      *> rules: [GR-7.3.15.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.15.4 GR4 e: "A reference to a data item specified in
      *> a FILE STATUS clause that tests for '04' shall be flagged."
      *> Here an item that no FILE STATUS clause names is compared with
      *> it. The directive is the same: the control of
      *> flag_14_status_04_of_the_status_item, which fails when the
      *> marked line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103F4SC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M103F4SC.dat"
               FILE STATUS IS W-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(2).
       WORKING-STORAGE SECTION.
       01 W-FS PIC XX.
       01 W-X PIC XX VALUE "04".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
       >>FLAG-14 I-O-STATUS-04 ON
<<         IF W-X = "04"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           CLOSE F1
           STOP RUN.
