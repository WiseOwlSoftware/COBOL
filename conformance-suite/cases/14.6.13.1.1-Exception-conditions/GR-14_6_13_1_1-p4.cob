      *>--- conformance-case
      *> id: GR-14_6_13_1_1-p4
      *> rules: [GR-14.6.13.1.1-p4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.1. The unchecked and the checked arm. An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOLINK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "iolink.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       M.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END CONTINUE END-READ.
           DISPLAY FS " [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F.
           OPEN INPUT F.
       >>TURN EC-I-O-AT-END CHECKING ON
           READ F AT END CONTINUE END-READ.
           DISPLAY FS " [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F.
           STOP RUN.
