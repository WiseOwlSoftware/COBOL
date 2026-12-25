      *>--- conformance-case
      *> id: pb5612_merge_in_output_procedure_fatal_2002
      *> rules: [2002-GR-14.8.23.3-8, 2014-GR-14.9.23.3-8,
      *>    2002-GR-14.5.12.1.5-T14.107]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.8.23.3 GR8: "The range of the output procedure
      *> shall not cause the execution of any MERGE, RELEASE, or the
      *> file format of the SORT statement." "If this rule is
      *> violated, the EC-SORT-MERGE-ACTIVE exception condition is
      *> set to exist". Here a MERGE in the output procedure of a
      *> MERGE. The inner statement has a sort file and files of its
      *> own, so nothing else is wrong with it. The USE procedure
      *> shows the name of the exception condition and ends the run
      *> unit; without the exception AFTER INNER is displayed.
           >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MINMERGEX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "minmergex1.srt".
           SELECT SW2 ASSIGN TO "minmergex2.srt".
           SELECT I1 ASSIGN TO "minmergex-1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I2 ASSIGN TO "minmergex-2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I3 ASSIGN TO "minmergex-3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I4 ASSIGN TO "minmergex-4.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FO ASSIGN TO "minmergex-o.dat"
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
           MERGE SW ON ASCENDING KEY S1-R
               USING I1 I2 OUTPUT PROCEDURE IS OUT-S
           DISPLAY "AFTER OUTER"
           STOP RUN.
       OUT-S SECTION.
       OUT-P.
           RETURN SW AT END DISPLAY "NO RECORD" END-RETURN
           DISPLAY "FIRST " S1-R
           MERGE SW2 ON ASCENDING KEY S2-R
               USING I3 I4 GIVING FO
           DISPLAY "AFTER INNER".
