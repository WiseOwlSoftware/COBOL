      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-23-2
      *> rules: [2002-GR-14.8.26.3-23, 2002-GR-14.6.8.2-4,
      *>    2014-GR-14.9.26.3-23, GR-14.9.27.4-24, 2014-GR-14.7.8.2-4,
      *>    GR-14.7.9.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.8.26.3 GR23: "The RETRY phrase is used to control
      *> the behavior of an OPEN statement when the open mode or
      *> sharing mode requested conflicts with those of other file
      *> connectors that are currently associated with the physical
      *> file. The I-O status is set in accordance with the rules in
      *> 14.6.8, RETRY phrase." FA, an external file connector, holds
      *> the file with SHARING WITH NO OTHER. Without the phrase the
      *> OPEN of FB is unsuccessful, 61. With it the number of
      *> further attempts is the value of the user-defined function
      *> FREEFA, "determined when the function is referenced at
      *> runtime" (§2002:8.4.2.2.3 GR1). FREEFA closes FA, which
      *> releases the file lock (§2002:14.8.6.3 GR9), and returns 3.
      *> When the expression is evaluated is not said, and does not
      *> matter: evaluated before the first attempt, that attempt
      *> finds the file free; evaluated after it has failed
      *> (§2002:14.6.8.2 GR4a), one of the three further attempts
      *> does, "the statement is successful and the results are as if
      *> the file sharing or record operation conflict had never
      *> occurred" (GR4). The status is 00 and FB is open. A compiler
      *> that ignores the phrase never references the function and
      *> ends with 61. The later texts have the same rules:
      *> §2014:14.9.26.3 GR23, §2023:14.9.27.4 GR24, and
      *> §2014:14.7.8.2, §2023:14.7.9.3 for the phrase.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FREEFA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "opnfree.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD FA IS EXTERNAL.
       01 FA-R PIC X(4).
       LINKAGE SECTION.
       01 TRIES PIC 9.
       PROCEDURE DIVISION RETURNING TRIES.
       MAIN-P.
           CLOSE FA
           DISPLAY "FA CLOSED"
           MOVE 3 TO TRIES
           GOBACK.
       END FUNCTION FREEFA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNFREE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FREEFA.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEED ASSIGN TO "opnfree.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FA ASSIGN TO "opnfree.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER.
           SELECT FB ASSIGN TO "opnfree.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FB-ST.
       DATA DIVISION.
       FILE SECTION.
       FD SEED.
       01 SEED-R PIC X(4).
       FD FA IS EXTERNAL.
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
           DISPLAY "FB REFUSED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT SEED
           MOVE "DATA" TO SEED-R
           WRITE SEED-R
           CLOSE SEED
           OPEN INPUT SHARING WITH NO OTHER FA
           OPEN INPUT SHARING WITH ALL OTHER FB
           DISPLAY "WITHOUT RETRY " FB-ST
           OPEN INPUT SHARING WITH ALL OTHER
               RETRY FUNCTION FREEFA TIMES FB
           DISPLAY "WITH RETRY " FB-ST
           IF FB-ST = "00"
               READ FB AT END DISPLAY "AT END" END-READ
               DISPLAY "RECORD " FB-R
               CLOSE FB
           END-IF
           OPEN INPUT SHARING WITH READ ONLY FA
           OPEN INPUT SHARING WITH ALL OTHER FB
           DISPLAY "OPEN MODE INPUT " FB-ST
           CLOSE FB
           OPEN I-O SHARING WITH ALL OTHER RETRY 2 TIMES FB
           DISPLAY "OPEN MODE I-O " FB-ST
           CLOSE FA
           OPEN I-O SHARING WITH ALL OTHER RETRY 2 TIMES FB
           DISPLAY "FA CLOSED, OPEN MODE I-O " FB-ST
           CLOSE FB
           STOP RUN.
       END PROGRAM OPNFREE.
