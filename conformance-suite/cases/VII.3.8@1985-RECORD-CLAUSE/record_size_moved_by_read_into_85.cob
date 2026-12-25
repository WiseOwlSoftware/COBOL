      *>--- conformance-case
      *> id: record_size_moved_by_read_into_85
      *> rules: [1985-GR-VII.3.8.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.8.4 GR1: "If the RECORD clause is not specified,
      *> the size of each data record is completely defined in the
      *> record description entry." §1985:VII.4.4.4 GR8b: READ INTO
      *> moves the current record "according to the rules for the MOVE
      *> statement", and "The size of the current record is determined
      *> by rules specified in the RECORD clause." The files have no
      *> RECORD clause. The record of F8 has 8 characters and that of
      *> F3 has 3; each is read into an item of 12 asterisks. The move
      *> puts the 8 or the 3 characters in the item and spaces after
      *> them. A record of another size gives other characters in the
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECSZIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F8 ASSIGN TO "RECSZIN8.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "RECSZIN3.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F8.
       01  R8.
           05  R8-A PIC X(5).
           05  R8-B PIC 9(3).
       FD  F3.
       01  R3 PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-INTO PIC X(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F8.
           MOVE "ABCDE123" TO R8.
           WRITE R8.
           MOVE "FGHIJ456" TO R8.
           WRITE R8.
           CLOSE F8.
           OPEN OUTPUT F3.
           MOVE "KLM" TO R3.
           WRITE R3.
           MOVE "NOP" TO R3.
           WRITE R3.
           CLOSE F3.
           OPEN INPUT F8 F3.
           PERFORM 3 TIMES
               MOVE "************" TO WS-INTO
               READ F8 INTO WS-INTO
                   AT END DISPLAY "END OF F8"
                   NOT AT END DISPLAY "[" WS-INTO "]"
               END-READ
           END-PERFORM.
           PERFORM 3 TIMES
               MOVE "************" TO WS-INTO
               READ F3 INTO WS-INTO
                   AT END DISPLAY "END OF F3"
                   NOT AT END DISPLAY "[" WS-INTO "]"
               END-READ
           END-PERFORM.
           CLOSE F8 F3.
           STOP RUN.
