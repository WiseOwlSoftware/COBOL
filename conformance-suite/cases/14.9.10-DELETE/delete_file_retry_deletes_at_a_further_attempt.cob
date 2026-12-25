      *>--- conformance-case
      *> id: delete_file_retry_deletes_at_a_further_attempt
      *> rules: [GR-14.9.10.4-15]
      *> accept: {from: 2023}
      *> requires: [A.3-31, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.4 GR15: "If the RETRY phrase is specified,
      *> additional attempts may be made to delete the file as
      *> specified in the rules in 14.7.9, RETRY phrase."
      *> §2023:14.7.9.3 GR4: "If the mass storage control system
      *> permits the requested access on one of these attempts, the
      *> statement is successful". The external file connector FA has
      *> the file open with sharing with no other. Without the phrase
      *> the DELETE FILE statement of FB has the status 62. With it the
      *> number of attempts is the value of the function A3DFF, which
      *> closes FA before it returns 3: the file is deleted, with the
      *> status 00 (whether the function is activated before or after
      *> the first attempt), and the last statement finds no file,
      *> status 05. A compiler that ignores the phrase, or makes no
      *> further attempt after the evaluation, displays 62 a second
      *> time.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. A3DFF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "A3DFR.DAT"
               ORGANIZATION IS SEQUENTIAL SHARING WITH NO OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD  FA IS EXTERNAL.
       01  FA-R PIC X(4).
       LINKAGE SECTION.
       01  TRIES PIC 9.
       PROCEDURE DIVISION RETURNING TRIES.
       P1.
           CLOSE FA
           MOVE 3 TO TRIES
           GOBACK.
       END FUNCTION A3DFF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3DFR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION A3DFF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "A3DFR.DAT"
               ORGANIZATION IS SEQUENTIAL SHARING WITH NO OTHER.
           SELECT FB ASSIGN TO "A3DFR.DAT"
               ORGANIZATION IS SEQUENTIAL SHARING WITH NO OTHER
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  FA IS EXTERNAL.
       01  FA-R PIC X(4).
       FD  FB.
       01  FB-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT FA
           MOVE "DATA" TO FA-R
           WRITE FA-R
           DELETE FILE FB
               ON EXCEPTION DISPLAY "WITHOUT RETRY " ST
               NOT ON EXCEPTION DISPLAY "DELETED TOO EARLY " ST
           END-DELETE
           DELETE FILE FB RETRY FUNCTION A3DFF TIMES
               ON EXCEPTION DISPLAY "NOT DELETED " ST
               NOT ON EXCEPTION DISPLAY "WITH RETRY " ST
           END-DELETE
           DELETE FILE FB
           DISPLAY "ONCE MORE " ST
           STOP RUN.
       END PROGRAM A3DFR.
