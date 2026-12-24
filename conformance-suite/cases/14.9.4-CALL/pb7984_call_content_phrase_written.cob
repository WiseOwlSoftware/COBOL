      *>--- conformance-case
      *> id: pb7984_call_content_phrase_written
      *> rules: [SR-14.9.4.3-20, 2002-SR-14.8.4.2-17,
      *>    2014-SR-14.9.4.2-20]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7984. PAGE-COUNTER and a sum counter are permitted
      *> as receiving operands and no section of SR3 defines them, so
      *> the program-prototype CALL names them with BY CONTENT written.
      *> "BY CONTENT shall not be omitted when identifier-4 is an
      *> identifier that is permitted as a receiving operand"
      *> (§2002:14.8.4.2 SR17, §2014:14.9.4.2 SR20, §2023:14.9.4.3
      *> SR20). Where the formal parameter is BY VALUE, "BY VALUE is
      *> assumed" (GR9b) and there is no BY CONTENT to omit. The
      *> callee's store reaches no counter. The page is 1, and two
      *> details of 7 have summed to 14.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7984A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7984a.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F REPORT R1.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 7.
       REPORT SECTION.
       RD R1 CONTROL FINAL PAGE LIMIT 10 HEADING 1 FIRST DETAIL 2.
       01 D1 TYPE DE LINE PLUS 1.
          05 COLUMN 1 PIC 999 SOURCE N.
       01 F1 TYPE CF FINAL LINE PLUS 1.
          05 S1 COLUMN 1 PIC 9(4) SUM N.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           INITIATE R1.
           GENERATE D1.
           GENERATE D1.
           CALL "PB7984AS" AS NESTED USING BY CONTENT PAGE-COUNTER.
           CALL "PB7984AS" AS NESTED USING BY CONTENT S1.
           CALL "PB7984AV" AS NESTED USING PAGE-COUNTER.
           CALL "PB7984AV" AS NESTED USING S1.
           IF S1 = 14 DISPLAY "KEPT".
           TERMINATE R1.
           CLOSE F.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7984AS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(6).
       PROCEDURE DIVISION USING L.
           DISPLAY L.
           MOVE 9 TO L.
           GOBACK.
       END PROGRAM PB7984AS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7984AV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(6).
       PROCEDURE DIVISION USING BY VALUE L.
           DISPLAY L.
           MOVE 9 TO L.
           GOBACK.
       END PROGRAM PB7984AV.
       END PROGRAM PB7984A.
