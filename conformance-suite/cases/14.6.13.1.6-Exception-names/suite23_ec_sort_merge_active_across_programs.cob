      *>--- conformance-case
      *> id: suite23_ec_sort_merge_active_across_programs
      *> rules: [GR-14.6.13.1.6-T13.143]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6, Table 13: "EC-SORT-MERGE-ACTIVE | Fatal |
      *> File SORT or MERGE executed when one is already active";
      *> §2023:14.9.40.4 GR10: "If the range of the input procedure
      *> causes the execution of any MERGE, RETURN, or format 1 SORT
      *> statements, the EC-SORT-MERGE-ACTIVE exception condition is
      *> set to exist". S23SAS sorts once by itself, which is right,
      *> and once when the input procedure of the SORT of S23SAM calls
      *> it, which raises the condition. The procedure ends the run,
      *> because the result of the outer SORT is then undefined.
      *> Without the condition SECOND SORT DONE would print.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23SAM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "S23SAMW".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-R PIC 9.
       WORKING-STORAGE SECTION.
       01 M PIC X(6) VALUE "FIRST".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S23SAS" USING M
           MOVE "SECOND" TO M
           SORT SW ON ASCENDING KEY SW-R
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "END"
           STOP RUN.
       IN-P.
           MOVE 1 TO SW-R
           RELEASE SW-R
           CALL "S23SAS" USING M.
       OUT-P.
           RETURN SW AT END CONTINUE END-RETURN.
       END PROGRAM S23SAM.
       >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23SAS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S2 ASSIGN TO "S23SASW".
       DATA DIVISION.
       FILE SECTION.
       SD S2.
       01 S2-R PIC 9.
       LINKAGE SECTION.
       01 M PIC X(6).
       PROCEDURE DIVISION USING M.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-ACTIVE.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       SUB-S SECTION.
       SUB-P.
           SORT S2 ON ASCENDING KEY S2-R
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY M " SORT DONE"
           GOBACK.
       IN-P.
           MOVE 1 TO S2-R
           RELEASE S2-R.
       OUT-P.
           RETURN S2 AT END CONTINUE END-RETURN.
       END PROGRAM S23SAS.
