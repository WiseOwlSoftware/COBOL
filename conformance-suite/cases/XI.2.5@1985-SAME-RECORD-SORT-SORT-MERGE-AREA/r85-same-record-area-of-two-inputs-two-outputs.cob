      *>--- conformance-case
      *> id: r85-same-record-area-of-two-inputs-two-outputs
      *> rules: [1985-GR-XI.2.5.4-1, 1985-GR-VII.2.13.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.4 GR1 (and §1985:VII.2.13.4 GR2): "A logical record
      *> in the SAME RECORD AREA is considered as a logical record of
      *> each file open in the output mode whose file-name appears in
      *> this SAME RECORD AREA clause and of the most recently read file
      *> open in the input mode whose file-name appears in this SAME
      *> RECORD AREA clause."
      *> IN-1 and IN-2 are open in the input mode, OUT-1 and OUT-2 in the
      *> output mode, and the four share the area. After the READ of IN-1
      *> and then of IN-2 the area holds the record of IN-2, and it is a
      *> record of both output files: each writes it. (The record stays
      *> available after the first WRITE because the file is named in the
      *> clause, §1985:VII.4.7.4 GR3.) Fails if the area keeps the record
      *> of IN-1, or if a second output file has a record of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7ESRA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-1 ASSIGN TO "R7ESRA1".
           SELECT IN-2 ASSIGN TO "R7ESRA2".
           SELECT OUT-1 ASSIGN TO "R7ESRA3".
           SELECT OUT-2 ASSIGN TO "R7ESRA4".
       I-O-CONTROL.
           SAME RECORD AREA FOR IN-1 IN-2 OUT-1 OUT-2.
       DATA DIVISION.
       FILE SECTION.
       FD  IN-1.
       01  IN-1-REC PIC X(6).
       FD  IN-2.
       01  IN-2-REC PIC X(6).
       FD  OUT-1.
       01  OUT-1-REC PIC X(6).
       FD  OUT-2.
       01  OUT-2-REC PIC X(6).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IN-1.
           MOVE "FIRST" TO IN-1-REC.
           WRITE IN-1-REC.
           CLOSE IN-1.
           OPEN OUTPUT IN-2.
           MOVE "SECOND" TO IN-2-REC.
           WRITE IN-2-REC.
           CLOSE IN-2.
           OPEN INPUT IN-1 IN-2 OUTPUT OUT-1 OUT-2.
           READ IN-1 AT END DISPLAY "NO RECORD".
           DISPLAY "AFTER IN-1 " OUT-1-REC " " OUT-2-REC.
           READ IN-2 AT END DISPLAY "NO RECORD".
           DISPLAY "AFTER IN-2 " OUT-1-REC " " OUT-2-REC.
           WRITE OUT-1-REC.
           WRITE OUT-2-REC.
           CLOSE IN-1 IN-2 OUT-1 OUT-2.
           OPEN INPUT OUT-1.
           READ OUT-1 AT END DISPLAY "NO RECORD".
           DISPLAY "OUT-1 HOLDS " OUT-1-REC.
           CLOSE OUT-1.
           OPEN INPUT OUT-2.
           READ OUT-2 AT END DISPLAY "NO RECORD".
           DISPLAY "OUT-2 HOLDS " OUT-2-REC.
           CLOSE OUT-2.
           STOP RUN.
