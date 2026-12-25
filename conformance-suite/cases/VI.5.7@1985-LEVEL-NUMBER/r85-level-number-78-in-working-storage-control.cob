      *>--- conformance-case
      *> id: r85-level-number-78-in-working-storage-control
      *> rules: [1985-SR-VI.5.7.3-3, 1985-SR-IV.7.4-p6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-level-number-78-in-working-storage: the
      *> level-number of K is 77, so K is an item and has a picture.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C24C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  V PIC X(20).
       77  K PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       M.
           DISPLAY "RUN".
           STOP RUN.
