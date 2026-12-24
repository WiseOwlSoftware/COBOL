      *>--- conformance-case
      *> id: pb8185_file_phrase_sending_content
      *> rules: [GR-14.9.51.4-8, 2014-GR-14.9.47.3-6, 2002-GR-14.8.47.3-5,
      *>    GR-14.9.35.4-9, 2014-GR-14.9.33.3-8, 2002-GR-14.8.33.3-8,
      *>    GR-14.6.13.2-1, GR-14.6.13.2-2, 2014-GR-14.6.12.2-1,
      *>    2014-GR-14.6.12.2-2, 2002-GR-14.5.12.2-1, 2002-GR-14.5.12.2-2]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.12, A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> WRITE FILE and REWRITE FILE with FROM identifier-1 stand for "MOVE
      *> identifier-1 TO implicit-record-1" and the statement on that
      *> record (2023:14.9.51.4 GR8 and 14.9.35.4 GR9, 2014:14.9.47.3 GR6
      *> and 14.9.33.3 GR8, 2002:14.8.47.3 GR5 and 14.8.33.3 GR8).
      *> Identifier-1 is the sending operand of that MOVE, so the content
      *> of a numeric or boolean one is checked, as the record-name form's
      *> is (2023:14.6.13.2, 2014:14.6.12.2, 2002:14.5.12.2). The MOVE
      *> comes first: where the condition exists no record is written.
      *> A group, and a reference-modified numeric item, is alphanumeric
      *> and any content is valid.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8185F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB8185F.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT R ASSIGN TO "PB8185R.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK FILE STATUS IS FS.
           SELECT X ASSIGN TO "PB8185X.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(3).
       FD R.
       01 RR PIC X(3).
       FD X.
       01 XR.
          05 XK PIC X(3).
       WORKING-STORAGE SECTION.
       01 SEEN PIC X(10).
       01 FS PIC XX.
       01 RK PIC 9(2) VALUE 1.
       01 N-GROUP.
          05 N PIC 9(3).
       01 S-GROUP.
          05 S PIC S9(2) SIGN IS LEADING SEPARATE.
       01 B-GROUP.
          05 B PIC 1(3) USAGE DISPLAY.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CHECK-SECTION SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       CHECK-PARAGRAPH.
           MOVE "RAISED" TO SEEN.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARAGRAPH.
           OPEN OUTPUT F.
           PERFORM SET-UP.
           WRITE FR FROM N.
           DISPLAY "SEQUENTIAL WRITE RECORD NUMERIC " SEEN.
           PERFORM SET-UP.
           WRITE FILE F FROM N.
           DISPLAY "SEQUENTIAL WRITE FILE NUMERIC " SEEN.
           PERFORM SET-UP.
           WRITE FILE F FROM S.
           DISPLAY "SEQUENTIAL WRITE FILE SIGNED " SEEN.
           PERFORM SET-UP.
           WRITE FILE F FROM B.
           DISPLAY "SEQUENTIAL WRITE FILE BOOLEAN " SEEN.
           PERFORM SET-UP.
           WRITE FILE F FROM N-GROUP.
           DISPLAY "SEQUENTIAL WRITE FILE GROUP " SEEN.
           PERFORM SET-UP.
           WRITE FILE F FROM N (1:3).
           DISPLAY "SEQUENTIAL WRITE FILE MODIFIED " SEEN.
           PERFORM SET-UP.
           MOVE 123 TO N.
           WRITE FILE F FROM N.
           DISPLAY "SEQUENTIAL WRITE FILE VALID " SEEN.
           CLOSE F.
           OPEN I-O F.
           PERFORM READ-F 3 TIMES.
           PERFORM SET-UP.
           REWRITE FR FROM N.
           DISPLAY "SEQUENTIAL REWRITE RECORD NUMERIC " SEEN.
           PERFORM SET-UP.
           REWRITE FILE F FROM N.
           DISPLAY "SEQUENTIAL REWRITE FILE NUMERIC " SEEN.
           PERFORM SET-UP.
           REWRITE FILE F FROM S.
           DISPLAY "SEQUENTIAL REWRITE FILE SIGNED " SEEN.
           PERFORM SET-UP.
           REWRITE FILE F FROM B.
           DISPLAY "SEQUENTIAL REWRITE FILE BOOLEAN " SEEN.
           PERFORM SET-UP.
           MOVE B"101" TO B.
           REWRITE FILE F FROM B.
           DISPLAY "SEQUENTIAL REWRITE FILE VALID " SEEN.
           PERFORM READ-F.
           CLOSE F.
           OPEN INPUT F.
           PERFORM READ-F 3 TIMES.
           CLOSE F.
           OPEN OUTPUT R.
           PERFORM SET-UP.
           WRITE FILE R FROM N.
           DISPLAY "RELATIVE WRITE FILE NUMERIC " SEEN.
           PERFORM SET-UP.
           WRITE FILE R FROM B.
           DISPLAY "RELATIVE WRITE FILE BOOLEAN " SEEN.
           PERFORM SET-UP.
           MOVE -12 TO S.
           WRITE FILE R FROM S.
           DISPLAY "STATUS " FS.
           DISPLAY "RELATIVE WRITE FILE VALID " SEEN.
           CLOSE R.
           OPEN I-O R.
           PERFORM SET-UP.
           REWRITE FILE R FROM N.
           DISPLAY "RELATIVE REWRITE FILE NUMERIC " SEEN.
           PERFORM SET-UP.
           REWRITE FILE R FROM S.
           DISPLAY "RELATIVE REWRITE FILE SIGNED " SEEN.
           READ R.
           DISPLAY "RECORD [" RR "]".
           CLOSE R.
           OPEN OUTPUT X.
           PERFORM SET-UP.
           WRITE FILE X FROM N.
           DISPLAY "INDEXED WRITE FILE NUMERIC " SEEN.
           PERFORM SET-UP.
           WRITE FILE X FROM S.
           DISPLAY "INDEXED WRITE FILE SIGNED " SEEN.
           PERFORM SET-UP.
           MOVE 456 TO N.
           WRITE FILE X FROM N.
           DISPLAY "STATUS " FS.
           DISPLAY "INDEXED WRITE FILE VALID " SEEN.
           CLOSE X.
           OPEN I-O X.
           PERFORM SET-UP.
           REWRITE FILE X FROM N.
           DISPLAY "INDEXED REWRITE FILE NUMERIC " SEEN.
           PERFORM SET-UP.
           REWRITE FILE X FROM B.
           DISPLAY "INDEXED REWRITE FILE BOOLEAN " SEEN.
           READ X NEXT RECORD.
           DISPLAY "RECORD [" XR "]".
           CLOSE X.
           STOP RUN.
       SET-UP.
           MOVE "NOT RAISED" TO SEEN.
           MOVE "A2C" TO N-GROUP.
           MOVE "1X-" TO S-GROUP.
           MOVE "1X0" TO B-GROUP.
       READ-F.
           READ F
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY "RECORD [" FR "]"
           END-READ.
