      *>--- conformance-case
      *> id: pb7032_indexed_sort_using_random_flagged_85
      *> rules: [1985-SR-IX.2.4.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb7032_indexed_sort_using_85
      *> source-format: fixed
      *>---
      *> §1985:IX.2.4.3 SR1: "The ACCESS MODE IS RANDOM clause must not be
      *> specified for file-names specified in the USING or GIVING
      *> phrase of a SORT or MERGE statement." The USING file here is
      *> an indexed file with ACCESS MODE IS RANDOM.
      *> The line marked << is the violation: the SORT names that
      *> file in its USING phrase. The control is the same program
      *> with sequential access.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032I1F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "PB7032I1FI"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IN-KEY
               FILE STATUS IS WS-IN-ST.
           SELECT OUT-FILE ASSIGN TO "PB7032I1FO"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-OUT-ST.
           SELECT SORT-FILE ASSIGN TO "PB7032I1FS".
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
       01  WS-EOF           PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE.
           MOVE "10AAAA" TO IN-REC.
           WRITE IN-REC
               INVALID KEY DISPLAY "WRITE INVALID".
           MOVE "20BBBB" TO IN-REC.
           WRITE IN-REC
               INVALID KEY DISPLAY "WRITE INVALID".
           MOVE "30CCCC" TO IN-REC.
           WRITE IN-REC
               INVALID KEY DISPLAY "WRITE INVALID".
           CLOSE IN-FILE.
           SORT SORT-FILE ON DESCENDING KEY SORT-KEY
<<             USING IN-FILE GIVING OUT-FILE.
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
