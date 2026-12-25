      *>--- conformance-case
      *> id: suite23_external_file_status_in_one_entry
      *> rules: [GR-14.8.4.4-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.8.4.4: "For each external file connector, the rules
      *> specified in 12.4.5, File control entry General rule 1
      *> apply." §2023:12.4.5.3 GR1: the entries of one external file
      *> connector shall have "The same specification of the FILE STATUS
      *> clause, where data-name-4 shall reference the same
      *> corresponding external data item."
      *> S23FSS writes the clause as S23FSM does. S23FST writes none,
      *> a difference of the entries, so its CALL sets
      *> EC-EXTERNAL-FILE-MISMATCH and is not successful
      *> (§2023:14.9.4.4 GR3e). Checking for that condition alone is
      *> on, in every element (§2023:14.8.4.1).
      *> Fails if S23FST runs, which it does where the FILE STATUS
      *> clause is taken for no part of the entries' comparison, or if
      *> the entries of S23FSM and S23FSS are found to differ.
       >>TURN EC-EXTERNAL-FILE-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23FSM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "S23FSM.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS XF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XF-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 XF-ST PIC XX IS EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S23FSS"
               ON EXCEPTION
                   DISPLAY "S23FSS ["
                       FUNCTION TRIM(FUNCTION EXCEPTION-STATUS) "]"
               NOT ON EXCEPTION
                   DISPLAY "S23FSS RETURNED"
           END-CALL
           CALL "S23FST"
               ON EXCEPTION
                   DISPLAY "S23FST ["
                       FUNCTION TRIM(FUNCTION EXCEPTION-STATUS) "]"
               NOT ON EXCEPTION
                   DISPLAY "S23FST RETURNED"
           END-CALL
           DISPLAY "END"
           STOP RUN.
       END PROGRAM S23FSM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23FSS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "S23FSM.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS XF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XF-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 XF-ST PIC XX IS EXTERNAL.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "S23FSS RUNS"
           GOBACK.
       END PROGRAM S23FSS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23FST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "S23FSM.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL.
       01 XF-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 XF-ST PIC XX IS EXTERNAL.
       PROCEDURE DIVISION.
       SUB-P.
           DISPLAY "S23FST RUNS"
           GOBACK.
       END PROGRAM S23FST.
