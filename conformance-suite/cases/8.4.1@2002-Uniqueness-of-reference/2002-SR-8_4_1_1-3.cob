      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1-3
      *> rules: [2002-SR-8.4.1.1-3, 2014-SR-8.4.1.1-3,
      *>    2002-SR-8.10-T1.49]
      *> accept: [2002, 2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.1 SR3 (§2014:8.4.1.1 SR3): a name need not be
      *> qualified when "It is unique within the context of a VARYING
      *> clause."
      *> K is the data-name of two VARYING clauses, and each SOURCE K
      *> names the K of its own clause: the first item prints 1 2 3 and
      *> the second 4 5. The report file is read back character by
      *> character and its digits are shown.
      *> Fails if K is refused as ambiguous, or if the second SOURCE K
      *> takes the values of the first clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYWIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "VARYRPT".
           SELECT IN-FILE ASSIGN TO "VARYRPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-FILE
           REPORT IS R1.
       FD IN-FILE.
       01 IN-REC PIC X.
       WORKING-STORAGE SECTION.
       01 AT-END PIC X VALUE "N".
       01 DIGITS PIC X(8) VALUE SPACES.
       01 N PIC 9 VALUE 1.
       REPORT SECTION.
       RD R1.
       01 DET TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 9 OCCURS 3 STEP 2
                VARYING K FROM 1 BY 1 SOURCE K.
          05 COLUMN 10 PIC 9 OCCURS 2 STEP 2
                VARYING K FROM 4 BY 1 SOURCE K.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DET
           TERMINATE R1
           CLOSE RPT-FILE
           DISPLAY "GENERATED"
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
