      *>--- conformance-case
      *> id: write_unsuccessful_keeps_record_area
      *> rules: [GR-14.9.51.4-15, 1985-GR-VIII.4.9.4-15,
      *>    2002-GR-14.8.47.3-13, 2014-GR-14.9.47.3-14,
      *>    2002-GR-9.1.2-p1, GR-9.1.2-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.9.47.3 GR14: "If the execution of a WRITE statement
      *> is unsuccessful, the write operation does not take place, the
      *> content of the record area is unaffected, and the I-O status
      *> of the write file connector is set to a value indicating the
      *> cause of the condition".
      *>
      *> The second WRITE names relative record 2, which the first one
      *> wrote: the invalid key condition, 22, not a critical status,
      *> and the INVALID KEY phrase takes it. The record area still
      *> holds SECOND; the file, read back, holds FIRST in record 2, so
      *> the write did not take place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E13.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "c14e13.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  FR.
       01  R-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4).
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FR.
           MOVE 2 TO RK.
           MOVE "FIRST" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "FIRST REFUSED".
           DISPLAY "WRITE 1 " FS.
           MOVE "SECOND" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "INVALID KEY " FS.
           DISPLAY "AREA " R-REC.
           CLOSE FR.
           OPEN INPUT FR.
           MOVE 2 TO RK.
           READ FR INVALID KEY DISPLAY "NO RECORD".
           DISPLAY "FILE " R-REC.
           CLOSE FR.
           STOP RUN.
