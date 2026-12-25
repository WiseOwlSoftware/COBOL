      *>--- conformance-case
      *> id: e85-rel-statement-not-permitted-in-mode
      *> rules: [1985-GR-VIII.4.4.4-4, 1985-GR-VIII.1.3.4-L2.5,
      *>    1985-GR-VIII.4.5.4-1, 1985-GR-VIII.4.7.4-1]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32, A.3-34, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.4.4 GR4. Table 2 of the OPEN statement has an empty
      *> cell for each pair of a statement and an open mode below. The
      *> statement is unsuccessful, and the USE procedure of the file
      *> shows the I-O status (§1985:VIII.1.3.4, the logic errors): 47
      *> for READ and START, 48 for WRITE, 49 for DELETE and REWRITE.
      *> The first digit of the status alone is shown for two statements.
      *> A sequential WRITE to a file open in the I-O mode:
      *> §1985:VIII.1.3.4 gives 48 for a file that is not open in the
      *> I-O, output, or extend mode, and this one is open in the I-O
      *> mode (§2002:F.1 item 3: the previous standard does not say which
      *> status it is). A REWRITE in the extend mode: the mode is that of
      *> sequential access, no READ statement can come before the
      *> REWRITE, and 43 describes that too.
      *> Each USE procedure executes the next statement, for a file that
      *> no USE procedure in progress belongs to. A compiler that lets
      *> one of the statements succeed shows a line that begins with
      *> SUCCESSFUL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DRPM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L1 ASSIGN TO "S7DRPM1.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS L1-K
               FILE STATUS IS S1.
           SELECT L2 ASSIGN TO "S7DRPM2.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS L2-K
               FILE STATUS IS S2.
           SELECT L3 ASSIGN TO "S7DRPM3.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS L3-K
               FILE STATUS IS S3.
           SELECT L4 ASSIGN TO "S7DRPM4.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS L4-K
               FILE STATUS IS S4.
           SELECT L5 ASSIGN TO "S7DRPM5.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS L5-K
               FILE STATUS IS S5.
           SELECT L6 ASSIGN TO "S7DRPM6.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS L6-K
               FILE STATUS IS S6.
           SELECT L7 ASSIGN TO "S7DRPM7.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS L7-K
               FILE STATUS IS S7.
           SELECT L8 ASSIGN TO "S7DRPM8.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS L8-K
               FILE STATUS IS S8.
           SELECT L9 ASSIGN TO "S7DRPM9.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS L9-K
               FILE STATUS IS S9.
       DATA DIVISION.
       FILE SECTION.
       FD  L1.
       01  L1-R PIC X(4).
       FD  L2.
       01  L2-R PIC X(4).
       FD  L3.
       01  L3-R PIC X(4).
       FD  L4.
       01  L4-R PIC X(4).
       FD  L5.
       01  L5-R PIC X(4).
       FD  L6.
       01  L6-R PIC X(4).
       FD  L7.
       01  L7-R PIC X(4).
       FD  L8.
       01  L8-R PIC X(4).
       FD  L9.
       01  L9-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  S1 PIC XX.
       01  L1-K PIC 9(2) VALUE 1.
       01  S2 PIC XX.
       01  L2-K PIC 9(2) VALUE 1.
       01  S3 PIC XX.
       01  L3-K PIC 9(2) VALUE 1.
       01  S4 PIC XX.
       01  L4-K PIC 9(2) VALUE 1.
       01  S5 PIC XX.
       01  L5-K PIC 9(2) VALUE 1.
       01  S6 PIC XX.
       01  L6-K PIC 9(2) VALUE 1.
       01  S7 PIC XX.
       01  L7-K PIC 9(2) VALUE 1.
       01  S8 PIC XX.
       01  L8-K PIC 9(2) VALUE 1.
       01  S9 PIC XX.
       01  L9-K PIC 9(2) VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L1.
       D1-P.
           DISPLAY "DELETE FROM INPUT " S1.
           MOVE "K2V2" TO L2-R.
           WRITE L2-R.
           DISPLAY "SUCCESSFUL: WRITE TO INPUT".
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L2.
       D2-P.
           DISPLAY "WRITE TO INPUT " S2.
           START L3 KEY IS EQUAL TO L3-K.
           DISPLAY "SUCCESSFUL: START ON OUTPUT".
           STOP RUN.
       D3 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L3.
       D3-P.
           DISPLAY "START ON OUTPUT " S3.
           READ L4.
           DISPLAY "SUCCESSFUL: READ OF OUTPUT".
           STOP RUN.
       D4 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L4.
       D4-P.
           DISPLAY "READ OF OUTPUT " S4.
           MOVE "K2V2" TO L5-R.
           REWRITE L5-R.
           DISPLAY "SUCCESSFUL: REWRITE TO OUTPUT".
           STOP RUN.
       D5 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L5.
       D5-P.
           DISPLAY "REWRITE TO OUTPUT " S5.
           MOVE "K2V2" TO L6-R.
           WRITE L6-R.
           DISPLAY "SUCCESSFUL: SEQUENTIAL WRITE TO I-O".
           STOP RUN.
       D6 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L6.
       D6-P.
           DISPLAY "SEQUENTIAL WRITE TO I-O " S6 (1:1).
           READ L7.
           DISPLAY "SUCCESSFUL: READ OF EXTEND".
           STOP RUN.
       D7 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L7.
       D7-P.
           DISPLAY "READ OF EXTEND " S7.
           START L8 KEY IS EQUAL TO L8-K.
           DISPLAY "SUCCESSFUL: START ON EXTEND".
           STOP RUN.
       D8 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L8.
       D8-P.
           DISPLAY "START ON EXTEND " S8.
           MOVE "K2V2" TO L9-R.
           REWRITE L9-R.
           DISPLAY "SUCCESSFUL: REWRITE TO EXTEND".
           STOP RUN.
       D9 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON L9.
       D9-P.
           DISPLAY "REWRITE TO EXTEND " S9 (1:1).
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT L1.
           MOVE "K1V1" TO L1-R.
           WRITE L1-R.
           CLOSE L1.
           OPEN INPUT L1.
           OPEN OUTPUT L2.
           MOVE "K1V1" TO L2-R.
           WRITE L2-R.
           CLOSE L2.
           OPEN INPUT L2.
           OPEN OUTPUT L3.
           OPEN OUTPUT L4.
           OPEN OUTPUT L5.
           OPEN OUTPUT L6.
           MOVE "K1V1" TO L6-R.
           WRITE L6-R.
           CLOSE L6.
           OPEN I-O L6.
           OPEN OUTPUT L7.
           MOVE "K1V1" TO L7-R.
           WRITE L7-R.
           CLOSE L7.
           OPEN EXTEND L7.
           OPEN OUTPUT L8.
           MOVE "K1V1" TO L8-R.
           WRITE L8-R.
           CLOSE L8.
           OPEN EXTEND L8.
           OPEN OUTPUT L9.
           MOVE "K1V1" TO L9-R.
           WRITE L9-R.
           CLOSE L9.
           OPEN EXTEND L9.
           DISPLAY "OPEN " S1 " " S2 " " S3 " " S4 " " S5
               " " S6 " " S7 " " S8 " " S9.
           DELETE L1 RECORD.
           DISPLAY "SUCCESSFUL: DELETE FROM INPUT".
           STOP RUN.
