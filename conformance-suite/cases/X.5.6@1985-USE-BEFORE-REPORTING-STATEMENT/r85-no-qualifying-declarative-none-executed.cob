      *>--- conformance-case
      *> id: r85-no-qualifying-declarative-none-executed
      *> rules: [1985-GR-X.5.6.4-1, 1985-GR-X.5.5.4-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:X.5.6.4 GR1 c (§1985:X.5.5.4 GR1 c has the same words):
      *> "Any declarative selected by applying rule 1b to each more
      *> inclusive containing program until rule 1b is applied to the
      *> outermost program. If no qualifying declarative is found, none
      *> is executed."
      *> The contained program has no declarative, and the USE procedure
      *> of the program that contains it has no GLOBAL phrase, so it does
      *> not qualify under b: the GENERATE statement of the contained
      *> program executes no USE procedure, that of the containing
      *> program executes its own (a). The detail is presented each time:
      *> LINE-COUNTER is 1, then 2. Fails if the procedure without GLOBAL
      *> is executed for the contained program's statement.
      *> The rule is shown with USE BEFORE REPORTING: where no USE AFTER
      *> EXCEPTION procedure applies to an unsuccessful input-output
      *> statement, what the program does after it is left to the
      *> implementor (§1985:VII.1.3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ENQA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "R7ENQA.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF GLOBAL REPORT IS R.
       WORKING-STORAGE SECTION.
       01  LC   PIC 9.
       01  LC-X REDEFINES LC PIC X.
       REPORT SECTION.
       RD  R GLOBAL.
       01  DTL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       UD SECTION.
           USE BEFORE REPORTING DTL.
       UD-P.
           DISPLAY "DECLARATIVE WITHOUT GLOBAL".
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT RPTF.
           INITIATE R.
           DISPLAY "CONTAINED PROGRAM".
           CALL "R7ENQB".
           MOVE LINE-COUNTER TO LC.
           DISPLAY "LINE " LC-X.
           DISPLAY "CONTAINING PROGRAM".
           GENERATE DTL.
           MOVE LINE-COUNTER TO LC.
           DISPLAY "LINE " LC-X.
           TERMINATE R.
           CLOSE RPTF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ENQB.
       PROCEDURE DIVISION.
       P-1.
           GENERATE DTL.
       P-2.
           EXIT PROGRAM.
       END PROGRAM R7ENQB.
       END PROGRAM R7ENQA.
