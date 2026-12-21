      *>--- conformance-case
      *> id: 2002-GR-13_16_41_3-18-2
      *> rules: [2002-GR-13.16.41.3-18]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.3 GR18 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F3SIZE.
      * §2002:13.16.41.3 GR18: with format 3, "the size of each record
      * is completely defined in the record description entry"; the
      * integers are only the smallest and largest. Format 3 is
      * variable-length here (GR17, DOC-A.1-148), so each WRITE writes
      * its own record's size, and READ INTO (GR16 b) sends exactly
      * the bytes read: the area's '*' fill never comes back.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "F3SIZE.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE
           RECORD CONTAINS 5 TO 20 CHARACTERS.
       01  SHORT-REC        PIC X(5).
       01  MID-REC          PIC X(12).
       01  LONG-REC         PIC X(20).
       WORKING-STORAGE SECTION.
       01  FS               PIC XX.
       01  WS-X             PIC X(20).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE ALL "*" TO LONG-REC
           MOVE "ABCDE" TO SHORT-REC
           WRITE SHORT-REC
           DISPLAY "W5 " FS
           MOVE ALL "*" TO LONG-REC
           MOVE "FGHIJKLMNOPQ" TO MID-REC
           WRITE MID-REC
           DISPLAY "W12 " FS
           MOVE "RSTUVWXYZ0123456789!" TO LONG-REC
           WRITE LONG-REC
           DISPLAY "W20 " FS
           CLOSE TFILE
           OPEN INPUT TFILE
           MOVE ALL "#" TO WS-X
           READ TFILE INTO WS-X
           DISPLAY "[" WS-X "]"
           MOVE ALL "#" TO WS-X
           READ TFILE INTO WS-X
           DISPLAY "[" WS-X "]"
           MOVE ALL "#" TO WS-X
           READ TFILE INTO WS-X
           DISPLAY "[" WS-X "]"
           READ TFILE AT END DISPLAY "END" END-READ
           CLOSE TFILE
           STOP RUN.
