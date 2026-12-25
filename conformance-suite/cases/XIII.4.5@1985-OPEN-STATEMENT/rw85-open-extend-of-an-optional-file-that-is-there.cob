      *>--- conformance-case
      *> id: rw85-open-extend-of-an-optional-file-that-is-there
      *> rules: [1985-GR-XIII.4.5.4-14]
      *> accept: [85]
      *> requires: [A.1-159, A.3-34, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.5.4 GR14: "For an optional file that is
      *> unavailable, the successful execution of an OPEN statement with
      *> an EXTEND phrase creates the file", as if by OPEN OUTPUT and
      *> CLOSE. The optional file of this program is available: a report
      *> with the line FIRST has been written to it. OPEN EXTEND does
      *> not create it then, so its line stays, and the line of the
      *> second report follows it. The file is read character by
      *> character, and its letters are shown, without the spaces and
      *> the line ends. Fails if OPEN EXTEND creates every optional
      *> file: FIRST is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AB05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL PRT ASSIGN TO "SE85AB05.TXT"
               FILE STATUS IS PRT-S.
           SELECT CHK ASSIGN TO "SE85AB05.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  PRT-S PIC XX.
       01  WHAT  PIC X(6).
       01  EOF   PIC X VALUE "N".
       01  N     PIC 99 VALUE 0.
       01  LETTERS-READ VALUE SPACES.
           05  LETTER PIC X OCCURS 20 TIMES.
       REPORT SECTION.
       RD  R1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(6) SOURCE IS WHAT.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           MOVE "FIRST" TO WHAT.
           PERFORM WRITE-REPORT.
           OPEN EXTEND PRT.
           DISPLAY "OPEN EXTEND " PRT-S.
           MOVE "SECOND" TO WHAT.
           PERFORM WRITE-REPORT.
           OPEN INPUT CHK.
           PERFORM READ-CHARACTER UNTIL EOF = "Y".
           CLOSE CHK.
           DISPLAY LETTERS-READ.
           STOP RUN.
       WRITE-REPORT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
       READ-CHARACTER.
           READ CHK AT END MOVE "Y" TO EOF.
           IF EOF = "N" AND CHK-REC NOT = SPACE
                   AND CHK-REC IS ALPHABETIC AND N < 20
               ADD 1 TO N
               MOVE CHK-REC TO LETTER (N).
