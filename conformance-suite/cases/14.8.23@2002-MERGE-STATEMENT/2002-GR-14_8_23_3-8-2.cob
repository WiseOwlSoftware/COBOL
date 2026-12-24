      *>--- conformance-case
      *> id: 2002-GR-14_8_23_3-8-2
      *> rules: [2002-GR-14.8.23.3-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.23.3 GR8: "The range of the output procedure
      *> shall not cause the execution of any MERGE, RELEASE, or the
      *> file format of the SORT statement." "If this rule is
      *> violated, the EC-SORT-MERGE-ACTIVE exception condition is
      *> set to exist". Here a RELEASE. Its record is that of SW2,
      *> the file of the SORT the program executes first: a merge
      *> file has no RELEASE at all. Such a RELEASE is also outside
      *> the input procedure of a SORT of its file, so
      *> EC-FLOW-RELEASE exists too (§2002:14.8.30.3 GR1), and the
      *> text does not say which of the two is raised. The USE
      *> procedure names both, shows a fixed line and ends the run
      *> unit; without an exception AFTER RELEASE is displayed. SORT
      *> is in 2002-GR-14_8_23_3-8.
           >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
           >>TURN EC-FLOW-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRELX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "mrelx1.srt".
           SELECT SW2 ASSIGN TO "mrelx2.srt".
           SELECT I1 ASSIGN TO "mrelx-1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I2 ASSIGN TO "mrelx-2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FO ASSIGN TO "mrelx-o.dat"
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
       FD FO.
       01 RO PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-ACTIVE
               EC-FLOW-RELEASE.
       H-P.
           DISPLAY "RELEASE REFUSED"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT I1 I2
           MOVE "0001" TO R1
           WRITE R1
           MOVE "0002" TO R2
           WRITE R2
           CLOSE I1 I2
           SORT SW2 ON ASCENDING KEY S2-R
               INPUT PROCEDURE IS IN-S GIVING FO
           DISPLAY "SORTED"
           MERGE SW ON ASCENDING KEY S1-R
               USING I1 I2 OUTPUT PROCEDURE IS OUT-S
           DISPLAY "AFTER MERGE"
           STOP RUN.
       IN-S SECTION.
       IN-P.
           MOVE "0003" TO S2-R
           RELEASE S2-R.
       OUT-S SECTION.
       OUT-P.
           RETURN SW AT END DISPLAY "NO RECORD" END-RETURN
           DISPLAY "FIRST " S1-R
           MOVE "0009" TO S2-R
           RELEASE S2-R
           DISPLAY "AFTER RELEASE".
