      *>--- conformance-case
      *> id: 2002-FMT-15_24_1
      *> rules: [2002-FMT-15.24.1, 2002-FMT-15.26.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.24.1 and §2002:15.26.1: FUNCTION EXCEPTION-FILE-N
      *> and FUNCTION EXCEPTION-LOCATION-N have no argument. Before
      *> any exception the first "is two national zeros"
      *> (§2002:15.24.2 1a) and the second "one national space
      *> character" (§2002:15.26.2 2a). After a READ that is at end
      *> the first is the I-O status in two national characters and
      *> the file-name "exactly as specified in the SELECT clause"
      *> (1b), and the second begins with the program's name.
           >>TURN EC-I-O CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCFLN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "excfln.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD TF.
       01 TF-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 LOC PIC N(80).
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION EXCEPTION-FILE-N = N"00" AND FUNCTION LENGTH
                  (FUNCTION EXCEPTION-FILE-N) = 2
               DISPLAY "FILE BEFORE OK"
           ELSE
               DISPLAY "FILE BEFORE WRONG"
           END-IF
           IF FUNCTION EXCEPTION-LOCATION-N = N" " AND FUNCTION
                  LENGTH (FUNCTION EXCEPTION-LOCATION-N) = 1
               DISPLAY "LOCATION BEFORE OK"
           ELSE
               DISPLAY "LOCATION BEFORE WRONG"
           END-IF
           OPEN OUTPUT TF
           CLOSE TF
           OPEN INPUT TF
           READ TF AT END DISPLAY "AT END" END-READ
           IF FUNCTION EXCEPTION-FILE-N = N"10TF" AND FUNCTION LENGTH
                  (FUNCTION EXCEPTION-FILE-N) = 4
               DISPLAY "FILE AFTER OK"
           ELSE
               DISPLAY "FILE AFTER WRONG"
           END-IF
           MOVE FUNCTION EXCEPTION-LOCATION-N TO LOC
           IF LOC (1:8) = N"EXCFLN; "
               DISPLAY "LOCATION AFTER OK"
           ELSE
               DISPLAY "LOCATION AFTER WRONG"
           END-IF
           CLOSE TF
           STOP RUN.
