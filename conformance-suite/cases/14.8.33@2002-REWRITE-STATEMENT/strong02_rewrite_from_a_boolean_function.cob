      *>--- conformance-case
      *> id: strong02_rewrite_from_a_boolean_function
      *> rules: [2002-SR-14.8.33.2-9]
      *> accept: [2002]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.2 SR9: "If identifier-1 references an intrinsic
      *> function and the FILE phrase is not specified, identifier-1
      *> shall reference an alphanumeric, boolean, or national
      *> function." Here it is the boolean function BOOLEAN-OF-INTEGER:
      *> 5 in eight boolean positions. The record is read back. Fails
      *> if the function is refused or the record is not replaced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02RWB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT B-FILE ASSIGN TO "s02rwb.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  B-FILE.
       01  B-REC PIC 1(8).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT B-FILE
           MOVE B"11111111" TO B-REC
           WRITE B-REC
           CLOSE B-FILE
           OPEN I-O B-FILE
           READ B-FILE
           REWRITE B-REC FROM FUNCTION BOOLEAN-OF-INTEGER (5 8)
           CLOSE B-FILE
           OPEN INPUT B-FILE
           READ B-FILE
           IF B-REC = B"00000101"
               DISPLAY "REWRITE BOOLEAN"
           END-IF
           CLOSE B-FILE
           STOP RUN.
