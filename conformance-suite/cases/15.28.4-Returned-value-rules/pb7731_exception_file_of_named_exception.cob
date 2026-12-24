      *>--- conformance-case
      *> id: pb7731_exception_file_of_named_exception
      *> rules: [RV-15.28.4-1, RV-15.29.4-1, 2014-RV-15.25.2-1,
      *>    2014-RV-15.26.2-1, RV-15.28.1-p1, RV-15.29.1-p1,
      *>    2014-RV-15.6-T22.19, 2014-RV-15.6-T22.20]
      *> accept: {from: 2014}
      *> portable: unverified
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7731. The control of
      *> pb7731_exception_file_of_last_exception. The GOBACK names the
      *> EC-I-O condition, so the value is "two alphanumeric spaces"
      *> (§2023:15.28.4 RV1b, §2014:15.25.2 RV1b), though the called
      *> program has just met a failed OPEN. COBOL-2002 has no such arm
      *> (§2002:15.23.2 RV1), so the test starts at 2014.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7731E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9(2).
       01 N PIC 9(2).
       01 LX PIC X(2).
       01 NX PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D1-P.
           MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE) TO L
           MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE-N) TO N
           MOVE L TO LX
           MOVE N TO NX
           DISPLAY "[" FUNCTION EXCEPTION-FILE "] " LX " " NX
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       MP.
           CALL "PB7731F"
           STOP RUN.
       END PROGRAM PB7731E.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7731F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT Miss-F ASSIGN TO "pb7731f.dat"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD Miss-F.
       01 R PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D1-P.
           GOBACK RAISING EXCEPTION EC-I-O-AT-END.
       END DECLARATIVES.
       M SECTION.
       MP.
           OPEN INPUT Miss-F
           GOBACK.
       END PROGRAM PB7731F.
