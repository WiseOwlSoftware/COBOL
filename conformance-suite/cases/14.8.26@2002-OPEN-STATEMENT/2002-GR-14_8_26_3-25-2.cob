      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-25-2
      *> rules: [2002-GR-14.8.26.3-25]
      *> accept: [2002]
      *> requires: [A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.26.3 GR25: an unsuccessful OPEN: "the physical
      *> file is not affected", then a) the I-O status is set, b)
      *> "The level-3 EC-I-O exception condition associated with the
      *> I-O status value is set to exist", and c) the USE procedure
      *> is executed. FA holds the file with SHARING WITH NO OTHER,
      *> so OPEN OUTPUT of FB, which would make it a new empty file,
      *> is unsuccessful with 61. Status 6x has the condition
      *> EC-I-O-FILE-SHARING (§2002:14.5.12.1.5 table 14), which
      *> FUNCTION EXCEPTION-STATUS names in the USE procedure. The
      *> record written before is still there.
           >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNFAIL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "opnfail.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH NO OTHER.
           SELECT FB ASSIGN TO "opnfail.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FB-ST.
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 FA-R PIC X(4).
       FD FB.
       01 FB-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FB-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FB.
       E-1-P.
           DISPLAY "STATUS " FB-ST
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT FA
           MOVE "KEEP" TO FA-R
           WRITE FA-R
           CLOSE FA
           OPEN INPUT FA
           DISPLAY "OPEN OUTPUT FB"
           OPEN OUTPUT FB
           READ FA
               AT END DISPLAY "THE FILE IS EMPTY"
               NOT AT END DISPLAY "RECORD " FA-R
           END-READ
           CLOSE FA
           STOP RUN.
