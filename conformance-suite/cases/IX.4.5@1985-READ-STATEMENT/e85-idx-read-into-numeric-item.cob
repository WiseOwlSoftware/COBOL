      *>--- conformance-case
      *> id: e85-idx-read-into-numeric-item
      *> rules: [1985-GR-IX.4.5.4-7]
      *> flag: {kind: syntax, at: [85], why: "the descriptions of the
      *>    records and of the item are in the program", conflict: "the
      *>    READ statement with the INTO phrase and the item W"}
      *> control: e85-idx-read-into-numeric-item-control
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.4 GR7: "The INTO phrase may be specified in a READ
      *> statement: a. If only one record description is subordinate to
      *> the file description entry, or b. If all record-names associated
      *> with file-name-1 and the data item referenced by identifier-1
      *> describe a group item or an elementary alphanumeric item." F has
      *> two records, neither of them an elementary numeric item, and
      *> identifier-1, W, is an elementary numeric item. The two lines
      *> marked << disagree; in the control
      *> e85-idx-read-into-numeric-item-control, which marks the same
      *> places, they agree.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DNIF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S7DNIF.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F-K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R.
           05 F-K PIC X(2).
           05 F-V PIC X(2).
       01  F-S PIC X(4).
       WORKING-STORAGE SECTION.
<<     01  W PIC 9(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "1234" TO F-S.
           WRITE F-S INVALID KEY DISPLAY "INVALID".
           CLOSE F.
           OPEN INPUT F.
<<         READ F INTO W AT END DISPLAY "EARLY END".
           DISPLAY "(" W ")".
           CLOSE F.
           STOP RUN.
