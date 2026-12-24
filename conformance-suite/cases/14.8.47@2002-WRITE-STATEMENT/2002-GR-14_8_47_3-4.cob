      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-4
      *> rules: [2002-GR-14.8.47.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR4: "The figurative constant SPACE when
      *> specified in the WRITE statement references one alphanumeric
      *> space character." WRITE FROM SPACE moves that one character
      *> to the record, and the MOVE rules fill the rest with spaces
      *> (§2002:14.8.24.3 GR4), so the record is read back as four
      *> spaces, not as the ZZZZ the record area held.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRSPACE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "wrspace.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ZZZZ" TO F-R
           WRITE F-R FROM SPACE
           MOVE "LAST" TO F-R
           WRITE F-R
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY "[" F-R "]"
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY "[" F-R "]"
           CLOSE F
           STOP RUN.
