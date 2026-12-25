      *>--- conformance-case
      *> id: pb8241_format_line_sequential_trailing_blanks
      *> rules: [GR-13.18.24.4-11]
      *> accept: {from: 2023}
      *> constructs: [format-clause-2002]
      *> requires: [A.3-23, A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8241. A line sequential file keeps no spaces at
      *> the end of a line. A record whose last item is a numeric
      *> item that holds spaces is still restored to the same
      *> internal representation (§2023:13.18.24.4 GR11), and so is
      *> the record after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8241C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p8241c.dat"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 200 CHARACTERS
           FORMAT NUMERIC CHARACTER DATA.
       01 F-REC.
          05 L-TEXT PIC X(2).
          05 G-LAST.
             10 L-LAST PIC S9(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "AB" TO L-TEXT.
           MOVE SPACES TO G-LAST.
           WRITE F-REC.
           MOVE "CD" TO L-TEXT.
           MOVE -7 TO L-LAST.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT F.
           MOVE ALL "Z" TO F-REC.
           READ F AT END DISPLAY "END" END-READ.
           DISPLAY "READ " FS " [" F-REC "]".
           READ F AT END DISPLAY "END" END-READ.
           DISPLAY "READ " FS " " L-TEXT.
           IF L-LAST = -7 DISPLAY "MINUS SEVEN" END-IF.
           CLOSE F.
           STOP RUN.
