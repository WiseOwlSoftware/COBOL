      *>--- conformance-case
      *> id: sort_input_procedure_calls_a_merge
      *> rules: [GR-14.9.40.4-10, 2002-GR-14.8.36.3-9]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR10: the range of the input procedure "includes
      *> all statements that are executed as the result of a transfer of
      *> control in the range of the input procedure", and "If the range
      *> of the input procedure causes the execution of any MERGE,
      *> RETURN, or format 1 SORT statements, the EC-SORT-MERGE-ACTIVE
      *> exception condition is set to exist". Here a MERGE:
      *> §2023:14.9.24.3 SR1 forbids it in the procedure itself, so it is
      *> in a contained program that the procedure calls. It has a sort
      *> file and files of its own, so nothing else is wrong with it. The
      *> USE procedure shows the name of the exception condition and ends
      *> the run unit; without the exception AFTER INNER is displayed.
           >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTICALM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srticalm1.srt".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 S1-R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SW ON ASCENDING KEY S1-R
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "AFTER OUTER"
           STOP RUN.
       IN-P.
           MOVE 1 TO S1-R
           RELEASE S1-R
           DISPLAY "IN THE RANGE"
           CALL "SRTICALMI"
           DISPLAY "BACK IN THE RANGE".
       OUT-P.
           RETURN SW AT END DISPLAY "NO RECORD" END-RETURN
           DISPLAY "OUTPUT".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTICALMI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW2 ASSIGN TO "srticalm2.srt".
           SELECT I3 ASSIGN TO "srticalm3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I4 ASSIGN TO "srticalm4.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FO ASSIGN TO "srticalmo.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD SW2.
       01 S2-R PIC 9(4).
       FD I3.
       01 R3 PIC 9(4).
       FD I4.
       01 R4 PIC 9(4).
       FD FO.
       01 RO PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-ACTIVE.
       H-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       INNER SECTION.
       INNER-P.
           OPEN OUTPUT I3 I4
           MOVE 3 TO R3
           WRITE R3
           MOVE 4 TO R4
           WRITE R4
           CLOSE I3 I4
           MERGE SW2 ON ASCENDING KEY S2-R
               USING I3 I4 GIVING FO
           DISPLAY "AFTER INNER"
           GOBACK.
       END PROGRAM SRTICALMI.
       END PROGRAM SRTICALM.
