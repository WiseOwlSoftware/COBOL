      *>--- conformance-case
      *> id: function_argument_that_may_not_receive_is_by_content
      *> rules: [GR-8.4.3.2.4-5, 2014-GR-8.4.2.2.3-5,
      *>    2002-GR-8.4.2.2.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.4 GR5b (§2014:8.4.2.2.3 GR5b): the argument is
      *> passed BY CONTENT although the formal parameter is BY
      *> REFERENCE where it is "any identifier that is not permitted as
      *> a receiving operand". LINAGE-COUNTER is such an identifier
      *> (§2023:8.4.3.14.3 SR2).
      *> The file is external, so the program and the function have one
      *> LINAGE-COUNTER. OPEN sets it to 1 and the WRITE statement of
      *> the function to 2 (§2023:13.18.34.4 GR7). The formal parameter
      *> keeps the 1 of the time of activation.
      *> A compiler that passes the counter itself shows 22.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FLCNT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "FLCNT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  LF IS EXTERNAL LINAGE IS 9 LINES.
       01  LF-REC PIC X(4).
       LINKAGE SECTION.
       01  L-X PIC 9.
       01  L-R PIC 9(2).
       PROCEDURE DIVISION USING BY REFERENCE L-X RETURNING L-R.
       MAIN-P.
           MOVE "LINE" TO LF-REC
           WRITE LF-REC
           COMPUTE L-R = LINAGE-COUNTER * 10 + L-X
           GOBACK.
       END FUNCTION FLCNT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLCNT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FLCNT.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "FLCNT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  LF IS EXTERNAL LINAGE IS 9 LINES.
       01  LF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT LF
           MOVE FUNCTION FLCNT (LINAGE-COUNTER) TO E
           DISPLAY "COUNTER AND ARGUMENT " E
           CLOSE LF
           STOP RUN.
       END PROGRAM PLCNT.
