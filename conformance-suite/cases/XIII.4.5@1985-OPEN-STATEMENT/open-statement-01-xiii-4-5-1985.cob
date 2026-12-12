      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_4_5_2
      *> rules: [1985-FMT-XIII.4.5.2]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.5.2 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWOPEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTOUT.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN EXTEND RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "OPEN OK".
           EXIT PROGRAM.
       END PROGRAM RWOPEN.
      *>--- test
      *> id: 1985-GR-XIII_4_5_4-1
      *> rules: [1985-GR-XIII.4.5.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.5.4 GR1 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENRW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWOUT"
               FILE STATUS IS FS.
           SELECT OPTIONAL OPT-FILE ASSIGN TO "RWOPT"
               FILE STATUS IS FS-OPT.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  OPT-FILE
           REPORT IS RPT-OPT.
       WORKING-STORAGE SECTION.
       01  FS     PIC XX.
       01  FS-OPT PIC XX.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RPT-OPT.
       01  DTL-OPT TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           DISPLAY "OUTPUT UNAVAILABLE " FS.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "CLOSE " FS.
           OPEN EXTEND RPT-FILE.
           DISPLAY "EXTEND AVAILABLE " FS.
           CLOSE RPT-FILE.
           DISPLAY "CLOSE " FS.
           OPEN OUTPUT RPT-FILE.
           DISPLAY "OUTPUT AVAILABLE " FS.
           CLOSE RPT-FILE.
           OPEN EXTEND OPT-FILE.
           DISPLAY "OPTIONAL EXTEND UNAVAILABLE " FS-OPT.
           CLOSE OPT-FILE.
           OPEN EXTEND OPT-FILE.
           DISPLAY "OPTIONAL EXTEND AVAILABLE " FS-OPT.
           CLOSE OPT-FILE.
           EXIT PROGRAM.
       END PROGRAM OPENRW.
      *>--- test
      *> id: g85_z02
      *> rules: [1985-GR-XIII.4.5.4-10]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.5.4 GR10 - OPEN EXTEND positions the report file
      *> immediately after the last logical record for that file, the
      *> last record written in it. The report is written with OPEN
      *> OUTPUT (FIRST-A, FIRST-B), closed, then reopened with OPEN
      *> EXTEND and written again (SECOND). Read back, the file holds
      *> the two earlier records, in order, followed by the new one.
      *> Observing the records: §1985:XIII.3.2.4 GR2 leaves the report
      *> file's logical record structure to the implementor; this
      *> compiler's choice is docs/conformance DOC-A.1-159 (one print
      *> line is one record, one byte per column, each followed by the
      *> host newline, or a form feed before a new page) and
      *> DOC-A.1-146 (c') (a report file is text, its records less
      *> trailing spaces). The file is read one byte per record
      *> (DOC-A.1-146 (a)); a carriage return is skipped, a line feed
      *> or form feed ends a record, and empty records (page padding)
      *> are not shown.
      *> Expected: REC 1 [FIRST-A], REC 2 [FIRST-B], REC 3 [SECOND].
      *> An EXTEND that rewrote the file shows only SECOND; one that
      *> positioned anywhere but after FIRST-B loses or reorders a
      *> record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85Z02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "G85Z02R".
           SELECT IN-FILE ASSIGN TO "G85Z02R".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-BYTE             PIC X.
       WORKING-STORAGE SECTION.
       01  WS-TEXT             PIC X(8) VALUE SPACES.
       01  WS-LINE             PIC X(30) VALUE SPACES.
       01  WS-I                PIC 99 VALUE 0.
       01  WS-N                PIC 9 VALUE 0.
       01  WS-EOF              PIC X VALUE "N".
       01  WS-N-E PIC X.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 10 LINES.
       01  DETL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1  PIC X(8) SOURCE WS-TEXT.
       PROCEDURE DIVISION.
       P-MAIN.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE "FIRST-A" TO WS-TEXT.
           GENERATE DETL.
           MOVE "FIRST-B" TO WS-TEXT.
           GENERATE DETL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN EXTEND RPT-FILE.
           INITIATE RPT.
           MOVE "SECOND" TO WS-TEXT.
           GENERATE DETL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           PERFORM P-TAKE UNTIL WS-EOF = "Y".
           CLOSE IN-FILE.
           PERFORM P-SHOW.
           EXIT PROGRAM.
       P-TAKE.
           READ IN-FILE
               AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N"
               IF IN-BYTE = SYM-LF OR IN-BYTE = SYM-FF
                   PERFORM P-SHOW
               ELSE
                   IF IN-BYTE NOT = SYM-CR AND WS-I < 30
                       ADD 1 TO WS-I
                       MOVE IN-BYTE TO WS-LINE (WS-I:1).
       P-SHOW.
           IF WS-I > 0
               ADD 1 TO WS-N
               MOVE WS-N TO WS-N-E
               DISPLAY "REC " WS-N-E " [" WS-LINE (1:WS-I) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G85Z02.
