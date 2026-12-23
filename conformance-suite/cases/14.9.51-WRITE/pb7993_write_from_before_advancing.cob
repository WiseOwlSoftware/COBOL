      *>--- conformance-case
      *> id: pb7993_write_from_before_advancing
      *> rules: [GR-14.9.51.4-5, GR-14.6.4-7]
      *> accept: {from: 2023}
      *> requires: [A.3-37]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:14.6.4, the last paragraph: "... the identifiers
      *> within a statement are evaluated in left to right order as
      *> the first operation of the execution of that statement."
      *> The FROM phrase sends identifier-1 to the record by a MOVE
      *> (§2023:14.9.51.4 GR5), and identifier-1 stands before the
      *> ADVANCING phrase, whose count is the function P7993W.
      *> P7993W stores "zzzz" into the external item X and returns 1.
      *> DERIVATION. X is "aaaa" when the WRITE begins and its value
      *> is taken before the function runs: the record is aaaa. The
      *> file is a text file, so one of its records is that line.
      *> WHY IT CAN FAIL. A move that follows the function writes zzzz
      *> (kb/Work PB7993).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P7993W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) EXTERNAL.
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
       M-P.
           MOVE "zzzz" TO X
           MOVE 1 TO RES
           GOBACK.
       END FUNCTION P7993W.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7993WRT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION P7993W.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRF ASSIGN TO "P7993W.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD PRF.
       01 PR PIC X(4).
       WORKING-STORAGE SECTION.
       01 X PIC X(4) EXTERNAL.
       01 EOF PIC X VALUE "N".
       01 SEEN PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "aaaa" TO X
           OPEN OUTPUT PRF
           WRITE PR FROM X AFTER ADVANCING FUNCTION P7993W LINES
           CLOSE PRF
           OPEN INPUT PRF
           PERFORM UNTIL EOF = "Y"
             READ PRF AT END MOVE "Y" TO EOF
               NOT AT END
                 IF PR NOT = SPACES MOVE PR TO SEEN END-IF
             END-READ
           END-PERFORM
           CLOSE PRF
           DISPLAY "RECORD " SEEN " X " X
           STOP RUN.
       END PROGRAM P7993WRT.
