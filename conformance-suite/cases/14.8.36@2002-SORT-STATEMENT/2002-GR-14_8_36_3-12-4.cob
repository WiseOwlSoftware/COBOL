      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-12-4
      *> rules: [2002-GR-14.8.36.3-12, 2014-GR-14.9.36.3-13]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.3 GR12: "If the range of the output procedure
      *> causes the execution of any MERGE, RELEASE, or format 1 SORT
      *> statement, the EC-SORT-MERGE-ACTIVE exception condition is
      *> set to exist". Here a file format SORT in the output
      *> procedure of a SORT. The inner statement has a sort file and
      *> files of its own, so nothing else is wrong with it. The USE
      *> procedure shows the name of the exception condition and ends
      *> the run unit; without the exception AFTER INNER is
      *> displayed.
           >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SINSORTX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "sinsortx1.srt".
           SELECT SW2 ASSIGN TO "sinsortx2.srt".
           SELECT I1 ASSIGN TO "sinsortx-1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I2 ASSIGN TO "sinsortx-2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I3 ASSIGN TO "sinsortx-3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I4 ASSIGN TO "sinsortx-4.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FO ASSIGN TO "sinsortx-o.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 S1-R PIC X(4).
       SD SW2.
       01 S2-R PIC X(4).
       FD I1.
       01 R1 PIC X(4).
       FD I2.
       01 R2 PIC X(4).
       FD I3.
       01 R3 PIC X(4).
       FD I4.
       01 R4 PIC X(4).
       FD FO.
       01 RO PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-ACTIVE.
       H-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT I1 I2 I3 I4
           MOVE "0001" TO R1
           WRITE R1
           MOVE "0002" TO R2
           WRITE R2
           MOVE "0003" TO R3
           WRITE R3
           MOVE "0004" TO R4
           WRITE R4
           CLOSE I1 I2 I3 I4
           SORT SW ON ASCENDING KEY S1-R
               USING I1 OUTPUT PROCEDURE IS OUT-S
           DISPLAY "AFTER OUTER"
           STOP RUN.
       OUT-S SECTION.
       OUT-P.
           RETURN SW AT END DISPLAY "NO RECORD" END-RETURN
           DISPLAY "FIRST " S1-R
           SORT SW2 ON ASCENDING KEY S2-R
               USING I3 GIVING FO
           DISPLAY "AFTER INNER".
