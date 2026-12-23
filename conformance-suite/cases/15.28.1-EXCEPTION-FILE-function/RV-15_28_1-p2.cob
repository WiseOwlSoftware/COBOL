      *>--- conformance-case
      *> id: RV-15_28_1-p2
      *> rules: [RV-15.28.1-p2, RV-15.29.1-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.28.1; §2023:15.29.1. EXCEPTION-FILE and
      *> EXCEPTION-FILE-N return the current I-O status of a connector.
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCLOSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT In-F ASSIGN TO "exclose.dat" FILE STATUS IS FS.
           SELECT Other-F ASSIGN TO "exother.dat" FILE STATUS IS FO.
       DATA DIVISION.
       FILE SECTION.
       FD In-F.
       01 R PIC X(5).
       FD Other-F.
       01 O PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 FO PIC XX.
       01 X-NAME PIC X(10).
       PROCEDURE DIVISION.
      *> §2023:15.28.1, §2023:15.28.4 RV2 b, §2023:15.29.4 RV2 b: with
      *> an argument the functions give the I-O status value of the named
      *> connector. A successful CLOSE after an AT END sets it to 00
      *> (§2023:9.1.13.1), also with EC-I-O checking enabled, while the
      *> form with no argument still gives the last exception, 10In-F.
       MAIN-PARA.
           OPEN OUTPUT In-F
           PERFORM SHOW-IT
           WRITE R FROM "HELLO"
           CLOSE In-F
           OPEN INPUT In-F
           READ In-F AT END CONTINUE END-READ
           PERFORM SHOW-IT
           READ In-F AT END CONTINUE END-READ
           PERFORM SHOW-IT
           CLOSE In-F
           PERFORM SHOW-IT
       >>TURN EC-I-O CHECKING ON
           OPEN INPUT In-F
           READ In-F AT END CONTINUE END-READ
           READ In-F AT END CONTINUE END-READ
           PERFORM SHOW-IT
           DISPLAY "NOARG [" FUNCTION EXCEPTION-FILE "]"
           CLOSE In-F
           PERFORM SHOW-IT
           DISPLAY "NOARG [" FUNCTION EXCEPTION-FILE "]"
           OPEN OUTPUT Other-F
           DISPLAY "OTHER [" FUNCTION EXCEPTION-FILE (Other-F) "]"
           DISPLAY "NOARG [" FUNCTION EXCEPTION-FILE "]"
           CLOSE Other-F
           MOVE FUNCTION EXCEPTION-FILE (In-F) TO X-NAME
           DISPLAY "ALPHANUMERIC [" X-NAME "]"
           STOP RUN.
       SHOW-IT.
           DISPLAY FS " [" FUNCTION EXCEPTION-FILE (In-F) "] ["
               FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N (In-F))
               "]".
