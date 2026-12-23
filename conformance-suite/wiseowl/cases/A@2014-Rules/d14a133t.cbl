       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A133T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d14a133.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K
               FILE STATUS IS FS
               SHARING WITH ALL OTHER.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 K PIC 9(4).
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN I-O F.
           DISPLAY "T-OPEN " FS.
           MOVE 1 TO K. DELETE F RECORD.
           DISPLAY "T-DEL1 " FS.
           MOVE 2 TO K. MOVE "TWO2" TO F-REC. REWRITE F-REC.
           DISPLAY "T-REW2 " FS.
           GOBACK.
