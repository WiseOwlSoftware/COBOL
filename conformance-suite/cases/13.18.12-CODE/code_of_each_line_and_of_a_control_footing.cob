      *>--- conformance-case
      *> id: code_of_each_line_and_of_a_control_footing
      *> rules: [GR-13.18.12.4-1, 2014-GR-13.18.12.3-1,
      *>    2002-GR-13.16.12.3-1, GR-13.18.12.4-3,
      *>    2014-GR-13.18.12.3-3, 2002-GR-13.16.12.3-3]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.12.4 GR1 (§2014:13.18.12.3 GR1, §2002:13.16.12.3
      *> GR1): the code "is automatically placed in the first
      *> characters of each logical record written to the report file
      *> for this report". A detail of R1 has two lines, so one
      *> GENERATE writes two records, and each begins with A1.
      *> GR3 of the same subclauses: identifier-1 "is evaluated at the
      *> start of the processing for each body group", during page
      *> advance processing or "whenever page advance processing is not
      *> performed". R2 is not divided into pages. Its code is B1 when
      *> the detail is processed and B2 when the TERMINATE statement
      *> processes the control footing, which is a body group.
      *> Fails if the code is put before the first line of a report
      *> group alone, or if it is evaluated by GENERATE and not by
      *> TERMINATE (B1END).
      *> The file is read back one character at a time. Blank lines are
      *> not shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7B3COD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "p7b3cod.txt".
           SELECT CHK ASSIGN TO "p7b3cod.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-CD PIC XX VALUE "??".
       01  W-END PIC X VALUE "N".
       01  W-I PIC 99 VALUE 0.
       01  W-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R1 CODE "A1".
       01  D1 TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(3) VALUE "ONE".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(3) VALUE "TWO".
       RD  R2 CODE IS W-CD CONTROL IS FINAL.
       01  D2 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  F2 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           INITIATE R2
           MOVE "B1" TO W-CD
           GENERATE D2
           MOVE "B2" TO W-CD
           TERMINATE R2
           CLOSE PRT
           OPEN INPUT CHK
           PERFORM UNTIL W-END = "Y"
               READ CHK
                   AT END MOVE "Y" TO W-END
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE CHK
           PERFORM SHOW-LINE
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A" OR CHK-REC = X"0C"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO W-I
                   MOVE CHK-REC TO W-LINE (W-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF W-LINE NOT = SPACES
               DISPLAY "[" W-LINE (1:6) "]"
           END-IF
           MOVE SPACES TO W-LINE
           MOVE 0 TO W-I.
