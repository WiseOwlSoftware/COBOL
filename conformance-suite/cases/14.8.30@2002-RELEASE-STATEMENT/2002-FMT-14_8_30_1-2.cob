      *>--- conformance-case
      *> id: 2002-FMT-14_8_30_1-2
      *> rules: [2002-FMT-14.8.30.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.30.1: RELEASE record-name-1 [ FROM { identifier-1
      *> | literal-1 } ]. The literal is in 2002-FMT-14_8_30_1. Here
      *> the first record is released without FROM and the second
      *> FROM an identifier; the third has no FROM and takes what was
      *> moved to the record area.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELFORM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "relform.srt".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-R PIC X(3).
       WORKING-STORAGE SECTION.
       01 W-X PIC X(3) VALUE "AAA".
       01 EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SW ON ASCENDING KEY SW-R
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           STOP RUN.
       IN-P.
           MOVE "CCC" TO SW-R
           RELEASE SW-R
           RELEASE SW-R FROM W-X
           MOVE "BBB" TO SW-R
           RELEASE SW-R.
       OUT-P.
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SW
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY SW-R
               END-RETURN
           END-PERFORM.
