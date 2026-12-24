      *>--- conformance-case
      *> id: 2002-GR-7_2_15_2-2
      *> rules: [2002-FMT-7.2.15.1, 2014-FMT-7.3.16.1,
      *>    2014-GR-7.3.16.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.15.1, the LISTING directive with OFF and with ON.
      *> The directives act on the listing alone: the item described
      *> under LISTING OFF is part of the program, and the sum is
      *> right. A compiler that refuses a directive, or that leaves out
      *> of the program what it leaves out of the listing, fails. The
      *> later text has the same format: §2014:7.3.16.1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LISTDFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 12.
       01 WS-B PIC 9(3) VALUE 30.
       >>LISTING OFF
       01 WS-C PIC 9(3) VALUE 0.
       >>LISTING ON
       01 WS-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD WS-A WS-B GIVING WS-C
           MOVE WS-C TO WS-E
           DISPLAY "SUM " WS-E
           DISPLAY "LISTING OK"
           STOP RUN.
