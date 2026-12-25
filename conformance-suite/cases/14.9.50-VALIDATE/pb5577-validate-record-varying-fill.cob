      *>--- conformance-case
      *> id: pb5577-validate-record-varying-fill
      *> rules: [GR-14.9.50.4-8, 2014-GR-14.9.46.3-8,
      *>    2002-GR-14.8.46.3-8, SR-14.9.50.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.50.4 GR8: "If identifier-1 references, in whole or
      *> in part, a record in the file section whose FD entry contains a
      *> RECORD clause with the VARYING phrase, identifier-1 shall be
      *> processed by the VALIDATE statement as though filled or extended
      *> on the right, as applicable, by spaces." The record length is
      *> the DEPENDING item's content (§2023:13.18.43.4 GR13a).
      *>   - REC-LEN 6: VREC is processed as "ABCDEF    ". F-TAIL
      *>     distributes "EF  "; F-NUM is spaces, invalid on format, so
      *>     its DEFAULT 42 is distributed and EC-VALIDATE-FORMAT raised.
      *>     The declarative and the DISPLAY after see VREC unchanged
      *>     (GR5: VALIDATE changes no content).
      *>   - VALIDATE F-TAIL, a part of the record, is filled the same.
      *>   - REC-LEN 10: the whole record is processed as it is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VRVF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "pb5577vrvf.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  VF
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON REC-LEN.
       01  VREC.
           05  F-HEAD    PIC X(4) DESTINATION O-HEAD.
           05  F-TAIL    PIC X(4) DESTINATION O-TAIL.
           05  F-NUM     PIC 99 DEFAULT 42 DESTINATION O-NUM.
       WORKING-STORAGE SECTION.
       01  REC-LEN       PIC 99.
       01  O-HEAD        PIC X(4) VALUE "----".
       01  O-TAIL        PIC X(4).
       01  O-NUM         PIC 99 VALUE 0.
       01  O-NUM-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY "EC-VALIDATE-FORMAT [" VREC "]".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           OPEN OUTPUT VF
           MOVE "ABCDEFGH12" TO VREC
           MOVE 6 TO REC-LEN
           VALIDATE VREC
           MOVE O-NUM TO O-NUM-E
           DISPLAY "[" O-HEAD "][" O-TAIL "][" O-NUM-E "] [" VREC "]"
           MOVE SPACES TO O-TAIL
           VALIDATE F-TAIL
           DISPLAY "F-TAIL [" O-TAIL "]"
           MOVE 10 TO REC-LEN
           VALIDATE VREC
           MOVE O-NUM TO O-NUM-E
           DISPLAY "[" O-HEAD "][" O-TAIL "][" O-NUM-E "] [" VREC "]"
           CLOSE VF
           STOP RUN.
