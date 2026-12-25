      *>--- conformance-case
      *> id: rewrite_line_partial_and_national_fill
      *> rules: [GR-14.9.35.4-17]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35, A.4.12]
      *> source-format: fixed
      *>---
      *> Fails if a REWRITE after a READ of part of a line succeeds, or
      *> if a shorter national record is not extended with national
      *> spaces.
      *> §2023:14.9.35.4 GR17 a): when the READ transferred only part of
      *> the record, the REWRITE is unsuccessful, status 44. The line
      *> has 12 characters, the record of S five: PART 44, and the line
      *> stays.
      *> GR17 c): the record of the file NF has two national characters,
      *> the line replaced four: national spaces are appended up to the
      *> length of the line. V reads the size of the line before and
      *> after: the same.
      *> The characters of a line sequential file are the implementor's
      *> (GR17 d). Where they do not include the national ones the WRITE
      *> has status 71, and no national record shows this rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLINEPN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "rwlinep.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT S ASSIGN TO "rwlinep.txt"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS SS.
           SELECT NF ASSIGN TO "rwlinen.txt"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS SN.
           SELECT V ASSIGN TO "rwlinen.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD L.
       01 LR PIC X(12).
       FD S.
       01 SR PIC X(5).
       FD NF.
       01 N4 PIC N(4).
       01 N2 PIC N(2).
       FD V RECORD IS VARYING IN SIZE FROM 1 TO 64 CHARACTERS
           DEPENDING ON LEN.
       01 VR PIC X(64).
       WORKING-STORAGE SECTION.
       01 SS PIC XX.
       01 SN PIC XX.
       01 LEN PIC 99.
       01 LEN-WAS PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON S NF.
       U-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT L
           MOVE "ABCDEFGHIJKL" TO LR
           WRITE LR
           CLOSE L
           OPEN I-O S
           READ S
           MOVE "VWXYZ" TO SR
           REWRITE SR
           DISPLAY "PART " SS
           CLOSE S
           OPEN INPUT L
           READ L
           DISPLAY "LINE " LR
           CLOSE L
           OPEN OUTPUT NF
           MOVE N"ABCD" TO N4
           WRITE N4
           IF SN = "71"
               DISPLAY "SAME SIZE"
               DISPLAY "NATIONAL SPACES"
               STOP RUN
           END-IF
           CLOSE NF
           PERFORM READ-SIZE
           MOVE LEN TO LEN-WAS
           OPEN I-O NF
           READ NF
           MOVE N"XY" TO N2
           REWRITE N2
           CLOSE NF
           PERFORM READ-SIZE
           IF LEN = LEN-WAS
               DISPLAY "SAME SIZE"
           ELSE
               DISPLAY "OTHER SIZE"
           END-IF
           OPEN INPUT NF
           READ NF
           IF N4 = N"XY  "
               DISPLAY "NATIONAL SPACES"
           ELSE
               DISPLAY "OTHER CHARACTERS"
           END-IF
           CLOSE NF
           STOP RUN.
       READ-SIZE.
           OPEN INPUT V
           READ V
           CLOSE V.
