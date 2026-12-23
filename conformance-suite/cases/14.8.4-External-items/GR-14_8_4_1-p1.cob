      *>--- conformance-case
      *> id: GR-14_8_4_1-p1
      *> rules: [GR-14.8.4.1-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.8.4.1 (External items). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2023 new-09 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CO1.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EX1 PIC X(8) EXTERNAL.
       PROCEDURE DIVISION.
       MAIN.
           CALL "CO2"
               ON EXCEPTION DISPLAY "EXC2"
               NOT ON EXCEPTION DISPLAY "NOT-EXC2"
           END-CALL.
           CALL "CO3"
               ON EXCEPTION DISPLAY "EXC3"
               NOT ON EXCEPTION DISPLAY "NOT-EXC3"
           END-CALL.
           CALL "CO4"
               ON EXCEPTION DISPLAY "EXC4"
               NOT ON EXCEPTION DISPLAY "NOT-EXC4"
           END-CALL.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING OFF
           CALL "CO4"
               ON EXCEPTION DISPLAY "EXC5"
               NOT ON EXCEPTION DISPLAY "NOT-EXC5"
           END-CALL.
           STOP RUN.
       END PROGRAM CO1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CO2.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EX1 PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "RAN2".
           GOBACK.
       END PROGRAM CO2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CO3.
       ENVIRONMENT DIVISION.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EX1 PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "RAN3".
           GOBACK.
       END PROGRAM CO3.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CO4.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EX1 PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "RAN4".
           GOBACK.
       END PROGRAM CO4.
