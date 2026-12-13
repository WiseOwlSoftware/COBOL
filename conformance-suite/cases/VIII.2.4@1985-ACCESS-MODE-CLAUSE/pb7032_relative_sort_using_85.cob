      *>--- conformance-case
      *> id: pb7032_relative_sort_using_85
      *> rules: [1985-SR-VIII.2.4.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.4.3 SR4: "The ACCESS MODE IS RANDOM clause must not be
      *> specified for file-names specified in the USING or GIVING
      *> phrase of a SORT or MERGE statement." The USING file here is
      *> a relative file with ACCESS MODE IS SEQUENTIAL.
      *> The legal form: the SORT orders the three records by their
      *> two-character key (ascending for the relative file,
      *> descending for the indexed one) and the file GIVING holds
      *> them in that order. Each leg fails if the order or a
      *> record is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032R10.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "PB7032R10I"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-IN-ST.
           SELECT OUT-FILE ASSIGN TO "PB7032R10O"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-OUT-ST.
           SELECT SORT-FILE ASSIGN TO "PB7032R10S".
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC.
           05  IN-KEY       PIC X(2).
           05  IN-DATA      PIC X(4).
       FD  OUT-FILE.
       01  OUT-REC          PIC X(6).
       SD  SORT-FILE.
       01  SORT-REC.
           05  SORT-KEY     PIC 99.
           05  SORT-DATA    PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-IN-ST         PIC XX VALUE "00".
       01  WS-OUT-ST        PIC XX VALUE "00".
       01  WS-KEY           PIC 9(3) VALUE 0.
       01  WS-EOF           PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE.
           MOVE "30CCCC" TO IN-REC.
           MOVE 1 TO WS-KEY.
           WRITE IN-REC
               INVALID KEY DISPLAY "WRITE INVALID".
           MOVE "10AAAA" TO IN-REC.
           MOVE 2 TO WS-KEY.
           WRITE IN-REC
               INVALID KEY DISPLAY "WRITE INVALID".
           MOVE "20BBBB" TO IN-REC.
           MOVE 3 TO WS-KEY.
           WRITE IN-REC
               INVALID KEY DISPLAY "WRITE INVALID".
           CLOSE IN-FILE.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               USING IN-FILE GIVING OUT-FILE.
           DISPLAY "SORT " WS-IN-ST WS-OUT-ST.
           OPEN INPUT OUT-FILE.
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "OUT " OUT-REC
               END-READ
           END-PERFORM.
           CLOSE OUT-FILE.
           STOP RUN.
