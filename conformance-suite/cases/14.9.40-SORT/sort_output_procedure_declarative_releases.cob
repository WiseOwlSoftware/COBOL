      *>--- conformance-case
      *> id: sort_output_procedure_declarative_releases
      *> rules: [GR-14.9.40.4-13, 2014-GR-14.9.36.3-13,
      *>    2002-GR-14.8.36.3-12]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR13 (§2014:14.9.36.3 GR13, §2002:14.8.36.3
      *> GR12): the range of the output procedure includes "all
      *> statements in declarative procedures that are executed as a
      *> result of the execution of statements in the range of the output
      *> procedure", and a RELEASE in it sets EC-SORT-MERGE-ACTIVE. The
      *> output procedure opens a file that does not exist: its USE
      *> procedure has the RELEASE. The USE procedure of the exception
      *> condition ends the run unit.
           >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTODCLR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "srtodclr.tmp".
           SELECT NF ASSIGN TO "srtodclrn.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC 9.
       FD NF.
       01 NR PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-NF SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON NF.
       U-NF-P.
           DISPLAY "OPEN " FS
           MOVE 2 TO SR
           RELEASE SR
           DISPLAY "RELEASED".
       U-EC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-ACTIVE.
       U-EC-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SORT SW ON ASCENDING KEY SR
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S
           DISPLAY "AFTER THE SORT"
           STOP RUN.
       IN-S SECTION.
       IN-P.
           MOVE 1 TO SR
           RELEASE SR.
       OUT-S SECTION.
       OUT-P.
           RETURN SW
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY "RETURNED " SR (1:1)
           END-RETURN
           OPEN INPUT NF
           DISPLAY "AFTER THE OPEN".
