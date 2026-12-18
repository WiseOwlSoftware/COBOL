      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-20
      *> rules: [2002-GR-14.8.47.3-20]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR20 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: How can a 2002 program force end of reel/unit to be
      *> recognized within the externally defined boundaries?
      *> Recognition and the volumes depend on the implementor and
      *> media, so is the swap observable? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTREEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUTF ASSIGN TO "WRTREEL.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  OUTF.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       01  WS-I PIC 9 VALUE 0.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUTF
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
               MOVE SPACES TO OUT-REC
               STRING "REC" WS-I DELIMITED BY SIZE INTO OUT-REC
               WRITE OUT-REC
           END-PERFORM
           DISPLAY "WRITE STATUS " WS-FS
           CLOSE OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL WS-EOF = "Y"
               READ OUTF
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY OUT-REC(1:4)
               END-READ
           END-PERFORM
           CLOSE OUTF
           STOP RUN.
