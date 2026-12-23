      *>--- conformance-case
      *> id: 2002-GR-14_8_33_3-2
      *> rules: [2002-GR-14.8.33.3-2]
      *> accept: [2002]
      *> requires: [A.3-32, A.3-34, A.3-35]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.33.3 GR2: "The rewrite file connector shall have
      *> an open mode of I-O. If the open mode is some other value or
      *> the file is not open, the I-O status in the rewrite file
      *> connector is set to '49' and the execution of the REWRITE
      *> statement is unsuccessful." A REWRITE of a file open in
      *> input mode, in extend mode and closed each set 49; the USE
      *> procedure shows it and goes on at the next statement. The
      *> REWRITE in I-O mode is successful, and only its record is in
      *> the file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWMODE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwmode.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       E-1-P.
           DISPLAY "USE " FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "OLD" TO F-R
           WRITE F-R
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "AT END" END-READ
           MOVE "INP" TO F-R
           DISPLAY "INPUT"
           REWRITE F-R
           CLOSE F
           OPEN EXTEND F
           DISPLAY "EXTEND"
           REWRITE F-R FROM "EXT"
           CLOSE F
           DISPLAY "CLOSED"
           REWRITE F-R FROM "CLO"
           OPEN I-O F
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY "HOLDS " F-R
           REWRITE F-R FROM "NEW"
           DISPLAY "I-O " FS
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY "HOLDS " F-R
           CLOSE F
           STOP RUN.
