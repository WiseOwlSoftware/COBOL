      *>--- conformance-case
      *> id: pb344_use_mode_read_exception-use-85
      *> rules: [1985-GR-VII.4.6.4-5, 1985-SR-VII.4.4.3-2]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.6.4 GR5: "for any file open in the input mode or
      *> in the process of being opened in the input mode"
      *> §1985:VII.4.6.4 GR5: "for any file open in the output mode
      *> or in the process of being opened in the output mode"
      *> A USE ON INPUT procedure runs for a file open in the input
      *> mode (the READ at the end of the file, with no AT END
      *> phrase, is 10) and a USE ON OUTPUT procedure for a file open
      *> in the output mode (the READ ends 47).
      *> Sibling of the withdrawn pb344_use_mode_read_exception_85
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB344U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb344u.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S-ST.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 S-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IN SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-IN-P.
           DISPLAY "DECL-IN".
       D-OUT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       D-OUT-P.
           DISPLAY "DECL-OUT".
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           OPEN OUTPUT S.
           MOVE "AAAA" TO S-REC.
           WRITE S-REC.
           CLOSE S.
           OPEN INPUT S.
           READ S.
           DISPLAY "R1=" S-ST.
           READ S.
           DISPLAY "R2=" S-ST.
           CLOSE S.
           OPEN OUTPUT S.
           READ S.
           DISPLAY "UNREACHED".
           STOP RUN.
