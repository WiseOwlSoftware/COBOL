*>--- conformance-case
*> id: pb695_alternate_suppress_no_when
*> rules: [FMT-12.4.5.6.2, GR-12.4.5.6.4-6, FMT-12.4.5.1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:12.4.5.6.2: WITH and WHEN are not underlined, so each is optional: DUPLICATES SUPPRESS "XX" is DUPLICATES and
*> SUPPRESS WHEN "XX".
*> §2023:12.4.5.6.4 GR6: the record whose alternate key equals literal-1 has no alternate access path. So the walk by the
*> alternate key gives 01 and 03 and not 02; the walk by the prime key gives all three.
*> Fails if the clause is refused without the two words, or if the record 02 is in the first walk.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB695ALTSUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb695-alt-suppress-no-when.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-ALT DUPLICATES
                   SUPPRESS "XX"
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-ALT PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-FS  PIC X(2).
       01 WS-EOF PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "01" TO R-KEY. MOVE "AA" TO R-ALT. WRITE R.
           MOVE "02" TO R-KEY. MOVE "XX" TO R-ALT. WRITE R.
           MOVE "03" TO R-KEY. MOVE "BB" TO R-ALT. WRITE R.
           CLOSE F.
           OPEN INPUT F.
           DISPLAY "ALT-WALK:".
           MOVE LOW-VALUES TO R-ALT.
           START F KEY IS >= R-ALT
               INVALID KEY CONTINUE
           END-START.
           PERFORM UNTIL WS-EOF = 1
               READ F NEXT
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY "  KEY=" R-KEY " ALT=" R-ALT
               END-READ
           END-PERFORM.
           CLOSE F.
           MOVE 0 TO WS-EOF.
           OPEN INPUT F.
           DISPLAY "PRIME-WALK:".
           PERFORM UNTIL WS-EOF = 1
               READ F NEXT
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY "  KEY=" R-KEY
               END-READ
           END-PERFORM.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
