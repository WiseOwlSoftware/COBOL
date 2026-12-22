      *>--- conformance-case
      *> id: pb7694_external_file_strong_record
      *> rules: [GR-13.18.22.4-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7694. An external file's record may be strongly
      *> typed in COBOL-2002 and COBOL-2014: §2002:13.16.20.2 SR4
      *> (§2014:13.18.22.2 SR4) forbids the EXTERNAL clause for a
      *> strongly-typed group item, R writes none, and the TYPE and
      *> TYPEDEF clauses have no rule about a file. COBOL-2023 adds one
      *> (§2023:13.18.22.3 SR5,
      *> pb1212-external-file-record-strong-type).
      *> §2002:13.16.20.3 GR2 - the file connector is external and "The
      *> data contained in all record description entries subordinate
      *> to that file description entry is external". The subprogram
      *> describes the same file, so it sees the record area the main
      *> program set (ABC 12), writes it through the connector the main
      *> program opened, and changes the area the main program then
      *> reads (XYZ 34). Both records are in the file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7694MN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7694.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL.
       01 R TYPE ST.
       WORKING-STORAGE SECTION.
       01 ST TYPEDEF STRONG.
          05 A PIC X(3).
          05 N PIC 9(2).
       01 SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "ABC" TO A OF R.
           MOVE 12 TO N OF R.
           CALL "PB7694SB".
           DISPLAY "MAIN " A OF R " " N OF R.
           WRITE R.
           CLOSE F.
           OPEN INPUT F.
           PERFORM UNTIL SW = "Y"
             READ F
               AT END MOVE "Y" TO SW
               NOT AT END DISPLAY "READ " A OF R " " N OF R
             END-READ
           END-PERFORM.
           CLOSE F.
           STOP RUN.
       END PROGRAM PB7694MN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7694SB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7694.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL.
       01 R TYPE ST.
       WORKING-STORAGE SECTION.
       01 ST TYPEDEF STRONG.
          05 A PIC X(3).
          05 N PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SUB " A OF R " " N OF R.
           WRITE R.
           MOVE "XYZ" TO A OF R.
           MOVE 34 TO N OF R.
           EXIT PROGRAM.
       END PROGRAM PB7694SB.
