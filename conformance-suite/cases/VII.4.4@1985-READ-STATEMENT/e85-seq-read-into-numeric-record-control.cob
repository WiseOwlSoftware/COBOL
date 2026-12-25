      *>--- conformance-case
      *> id: e85-seq-read-into-numeric-record-control
      *> rules: [1985-GR-VII.4.4.4-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.4.4 GR7: "The INTO phrase may be specified in a
      *> READ statement: a. If only one record description is
      *> subordinate to the file description entry, or b. If all
      *> record-names associated with file-name-1 and the data item
      *> referenced by identifier-1 describe a group item or an
      *> elementary alphanumeric item." F has two records, F-R and F-N.
      *> F-N is an elementary alphanumeric item. The control of
      *> e85-seq-read-into-numeric-record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85H1C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85H1C.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-R PIC X(4).
<<     01  F-N PIC X(4).
       WORKING-STORAGE SECTION.
       01  W PIC X(6).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "1234" TO F-R.
           WRITE F-R.
           CLOSE F.
           OPEN INPUT F.
<<         READ F INTO W AT END DISPLAY "EARLY END".
           DISPLAY "(" W ")".
           CLOSE F.
           STOP RUN.
