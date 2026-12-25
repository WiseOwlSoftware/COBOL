      *>--- conformance-case
      *> id: SR-8_4_2_2_1-3
      *> rules: [SR-8.4.2.2.1-3]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.1 SR3: a name need not be qualified when "It is
      *> unique within the context of a VARYING clause."
      *> K is the data-name of two VARYING clauses, and each SOURCE K
      *> names the K of its own clause: the line of DL1 prints 1 2 3
      *> and that of DL2 4 5 6. The report file is read back character
      *> by character and its digits are shown.
      *> Fails if K is refused as ambiguous, or if the second SOURCE K
      *> takes the values of the first clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "RPTV.TXT".
           SELECT IN-FILE ASSIGN TO "RPTV.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R.
       FD  IN-FILE.
       01  IN-REC PIC X.
       WORKING-STORAGE SECTION.
       01 AT-END PIC X VALUE "N".
       01 DIGITS PIC X(8) VALUE SPACES.
       01 N PIC 9 VALUE 1.
       01  WS-LC PIC 9(3).
       01  WS-LC-E PIC ZZ9.
       REPORT SECTION.
       RD  R.
       01  DL1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 3 5 PIC 9 SOURCE K VARYING K FROM 1 BY 1.
       01  DL2 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 3 5 PIC 9 SOURCE K VARYING K FROM 4 BY 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT
           INITIATE R
           GENERATE DL1
           GENERATE DL2
           MOVE LINE-COUNTER OF R TO WS-LC
           MOVE WS-LC TO WS-LC-E
           DISPLAY "LINE " WS-LC-E
           TERMINATE R
           CLOSE RPT
           DISPLAY "DONE"
           OPEN INPUT IN-FILE
           PERFORM UNTIL AT-END = "Y"
               READ IN-FILE
                   AT END MOVE "Y" TO AT-END
                   NOT AT END
                       IF IN-REC IS NUMERIC
                           MOVE IN-REC TO DIGITS (N:1)
                           ADD 1 TO N
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           DISPLAY "PRINTED " DIGITS
           STOP RUN.
