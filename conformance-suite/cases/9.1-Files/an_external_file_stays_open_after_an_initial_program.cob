      *>--- conformance-case
      *> id: an_external_file_stays_open_after_an_initial_program
      *> rules: [GR-9.1.4-p2, 2014-GR-9.1.4-p2, 2002-GR-9.1.4-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:9.1.4 (§2014:9.1.4, §2002:9.1.4): an implicit CLOSE is
      *> executed "For initial file connectors described in a program
      *> when a GOBACK or an EXIT PROGRAM statement is executed in a
      *> called program in which they are described." An initial item is
      *> an internal one (§2023:8.6.4); a file connector with the
      *> EXTERNAL clause "is associated with the run unit rather than
      *> with any particular runtime element" (§2023:8.6.3).
      *> C8BXIS is an initial program: it opens the external file F for
      *> output, writes ONE and leaves with GOBACK. The connector stays
      *> in the output mode, so the main program, which describes F
      *> too, writes TWO without an OPEN: status 00, and 48 on a file
      *> that is not open. Both records are then read back. The file
      *> status of an external file is an external item.
      *> Fails if the return of an initial program closes every file
      *> that it describes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BXIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "C8BXI.DAT" FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL.
       01  F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  F-ST PIC XX IS EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "C8BXIS"
           MOVE "??" TO F-ST
           MOVE "TWO " TO F-REC
           WRITE F-REC
           DISPLAY "WRITE " F-ST
           CLOSE F
           OPEN INPUT F
           READ F AT END MOVE "NONE" TO F-REC END-READ
           DISPLAY F-REC
           READ F AT END MOVE "NONE" TO F-REC END-READ
           DISPLAY F-REC
           CLOSE F
           STOP RUN.
       END PROGRAM C8BXIM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BXIS IS INITIAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "C8BXI.DAT" FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F IS EXTERNAL.
       01  F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  F-ST PIC XX IS EXTERNAL.
       PROCEDURE DIVISION.
       SUB-P.
           OPEN OUTPUT F
           DISPLAY "OPEN " F-ST
           MOVE "ONE " TO F-REC
           WRITE F-REC
           GOBACK.
       END PROGRAM C8BXIS.
