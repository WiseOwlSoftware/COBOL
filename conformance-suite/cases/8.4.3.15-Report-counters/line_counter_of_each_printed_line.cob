      *>--- conformance-case
      *> id: line_counter_of_each_printed_line
      *> rules: [2002-GR-8.4.2.14.3-4, 2014-GR-8.4.2.15.3-4,
      *>    GR-8.4.3.15.4-4, 2002-SR-8.4.1.1.2-7, 2014-SR-8.4.1.1.2-9,
      *>    SR-8.4.2.2.3-9]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.14.3 GR4: "At the time each report line is printed,
      *> the value of LINE-COUNTER specifies the line number of the page
      *> on which the line is printed", and afterwards it is that of the
      *> last line, unless a NEXT GROUP clause is defined for the report
      *> group.
      *> Each line prints an at sign and LINE-COUNTER. The first detail
      *> line of the page is 3. ONE is on 3; TWO is on 4 and, two lines
      *> on, 6; NXT is on 7 and its NEXT GROUP PLUS 2 leaves
      *> LINE-COUNTER at 9 (§2002:13.16.35.3); ONE is then on 10. After
      *> each GENERATE the program shows LINE-COUNTER. The report file
      *> is read back and what stands after each at sign is shown, so
      *> how the file ends its lines does not matter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCPRINT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "LCPRINT.TXT".
           SELECT IN-FILE ASSIGN TO "LCPRINT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-FILE REPORT IS RPT.
       FD IN-FILE.
       01 IN-REC PIC X.
       WORKING-STORAGE SECTION.
       01 AT-END PIC X VALUE "N".
       01 WANTED PIC 9 VALUE 0.
       01 TWO-CHARS PIC X(2).
       01 L PIC Z9.
       REPORT SECTION.
       RD RPT PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15 FOOTING 18.
       01 ONE TYPE IS DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "@".
          05 COLUMN 2 PIC 99 SOURCE IS LINE-COUNTER.
       01 TWO TYPE IS DETAIL.
          05 LINE PLUS 1.
             10 COLUMN 1 PIC X VALUE "@".
             10 COLUMN 2 PIC 99 SOURCE IS LINE-COUNTER.
          05 LINE PLUS 2.
             10 COLUMN 1 PIC X VALUE "@".
             10 COLUMN 2 PIC 99 SOURCE IS LINE-COUNTER.
       01 NXT TYPE IS DETAIL LINE PLUS 1 NEXT GROUP PLUS 2.
          05 COLUMN 1 PIC X VALUE "@".
          05 COLUMN 2 PIC 99 SOURCE IS LINE-COUNTER.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE ONE
           PERFORM SHOW-COUNTER
           GENERATE TWO
           PERFORM SHOW-COUNTER
           GENERATE NXT
           PERFORM SHOW-COUNTER
           GENERATE ONE
           PERFORM SHOW-COUNTER
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL AT-END = "Y"
               READ IN-FILE
                   AT END MOVE "Y" TO AT-END
                   NOT AT END PERFORM TAKE-CHARACTER
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
       SHOW-COUNTER.
           MOVE LINE-COUNTER TO L
           DISPLAY "AFTER " L.
       TAKE-CHARACTER.
           EVALUATE WANTED
               WHEN 2
                   MOVE IN-REC TO TWO-CHARS (1:1)
                   MOVE 1 TO WANTED
               WHEN 1
                   MOVE IN-REC TO TWO-CHARS (2:1)
                   MOVE 0 TO WANTED
                   DISPLAY "PRINTED " TWO-CHARS
               WHEN OTHER
                   IF IN-REC = "@" MOVE 2 TO WANTED END-IF
           END-EVALUATE.
