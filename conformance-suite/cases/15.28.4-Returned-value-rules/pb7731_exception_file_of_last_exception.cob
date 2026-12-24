      *>--- conformance-case
      *> id: pb7731_exception_file_of_last_exception
      *> rules: [RV-15.28.4-1, RV-15.29.4-1, 2014-RV-15.25.2-1,
      *>    2014-RV-15.26.2-1, RV-15.28.1-p1, RV-15.29.1-p1,
      *>    2014-GR-9.1.12-p1]
      *> accept: {from: 2002}
      *> portable: unverified
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7731. The exception condition of a failed OPEN, set
      *> to exist in the calling program by RAISING LAST EXCEPTION, is
      *> the one raised (§2023:14.9.18.4 GR1b3a, §2014:14.9.13.3,
      *> §2002:14.8.13.3: "that exception condition is set to exist in
      *> the activating runtime element"), and it is associated with
      *> the called program's file. §2023:15.28.4 RV1c (§2014:15.25.2
      *> RV1c, §2002:15.23.2 RV1b): the value is the I-O status and
      *> "the file-name exactly as specified in the SELECT clause";
      *> EXCEPTION-FILE-N has the same characters. Two spaces are the
      *> value of a condition that a RAISING phrase names (RV1b), not
      *> of this one.
      *> Legs: GOBACK, EXIT PROGRAM, and the automatic propagation of
      *> PROPAGATE ON, which is "as if a GOBACK statement with the
      *> RAISING LAST EXCEPTION phrase were executed"
      *> (§2023:14.6.13.1.3 GR6). Status 35 is an OPEN INPUT of a file
      *> that is not present.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7731A.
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
           CALL "PB7731B"
           CALL "PB7731C"
           CALL "PB7731D"
           STOP RUN.
       END PROGRAM PB7731A.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7731B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT Miss-F ASSIGN TO "pb7731b.dat"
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
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       M SECTION.
       MP.
           OPEN INPUT Miss-F
           GOBACK.
       END PROGRAM PB7731B.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7731C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT Gone-File ASSIGN TO "pb7731c.dat"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD Gone-File.
       01 R PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D1-P.
           EXIT PROGRAM RAISING LAST EXCEPTION.
       END DECLARATIVES.
       M SECTION.
       MP.
           OPEN INPUT Gone-File
           GOBACK.
       END PROGRAM PB7731C.
       >>PROPAGATE ON
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7731D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT Lost-F ASSIGN TO "pb7731d.dat"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD Lost-F.
       01 R PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MP.
           OPEN INPUT Lost-F
           GOBACK.
       END PROGRAM PB7731D.
       >>PROPAGATE OFF
