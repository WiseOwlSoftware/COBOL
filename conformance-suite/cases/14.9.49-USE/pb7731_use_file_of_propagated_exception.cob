      *>--- conformance-case
      *> id: pb7731_use_file_of_propagated_exception
      *> rules: [GR-14.9.49.4-3]
      *> accept: {from: 2002}
      *> portable: unverified
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7731. §2023:14.9.49.4 GR3c and d (§2014:14.9.45.3
      *> GR3c and d, §2002:14.8.45.3 GR3c and d): a USE statement that
      *> names a file is selected when "the exception condition is
      *> associated with file-name-2". A contained program opens the
      *> global file of its container and hands the condition up with
      *> RAISING LAST EXCEPTION, which sets that condition to exist in
      *> the container (§2023:14.9.18.4 GR1b3a), so the container's
      *> procedure for the file runs, a level-2 name in the first call
      *> and a level-3 name in the second, though the USE statement
      *> without a file is written first. For NEW-F no USE statement
      *> names the file, and that one runs.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7731G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ONE-F ASSIGN TO "pb7731g1.dat"
               FILE STATUS IS FS.
           SELECT TWO-F ASSIGN TO "pb7731g2.dat"
               FILE STATUS IS FS.
           SELECT NEW-F ASSIGN TO "pb7731g3.dat"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD ONE-F IS GLOBAL.
       01 R1 PIC X.
       FD TWO-F IS GLOBAL.
       01 R2 PIC X.
       FD NEW-F IS GLOBAL.
       01 R3 PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D0 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D0-P.
           DISPLAY "ANY FILE"
           RESUME AT NEXT STATEMENT.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O FILE ONE-F.
       D1-P.
           DISPLAY "FILE ONE-F"
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION
               EC-I-O-PERMANENT-ERROR FILE TWO-F.
       D2-P.
           DISPLAY "FILE TWO-F"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       MP.
           CALL "PB7731H"
           CALL "PB7731I"
           CALL "PB7731J"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7731H.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D1-P.
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       M SECTION.
       MP.
           OPEN INPUT ONE-F
           GOBACK.
       END PROGRAM PB7731H.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7731I.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D1-P.
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       M SECTION.
       MP.
           OPEN INPUT TWO-F
           GOBACK.
       END PROGRAM PB7731I.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7731J.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D1-P.
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       M SECTION.
       MP.
           OPEN INPUT NEW-F
           GOBACK.
       END PROGRAM PB7731J.
       END PROGRAM PB7731G.
