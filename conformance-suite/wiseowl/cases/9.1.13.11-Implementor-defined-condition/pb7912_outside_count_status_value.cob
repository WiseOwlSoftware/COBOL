      *>--- conformance-case
      *> id: pb7912_outside_count_status_value
      *> rules: [GR-9.1.13.11-1, 2002-GR-9.1.12.9-1,
      *>    2014-GR-9.1.12.9-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> WiseOwl COBOL's determination D-IO-EVALUATED-CONDITION
      *> (docs/conformance): the I-O status of a WRITE that an
      *> exception condition ends while it reads the DEPENDING ON
      *> item of the record it formats is the implementor-defined
      *> 9B (§2023:9.1.13.11 GR1, §2002:9.1.12.9 GR1,
      *> §2014:9.1.12.9 GR1), the same for the WRITE statements a
      *> SORT makes. It is no permanent error: the next WRITE is
      *> successful.
       >>TURN EC-DATA-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7912H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7912H.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT S ASSIGN TO "PB7912H.SRT".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
           FORMAT CHARACTER DATA.
       01  R.
           05 K PIC X.
           05 T PIC X(2) OCCURS 1 TO 4 DEPENDING ON N.
       SD  S.
       01  SR PIC X(9).
       WORKING-STORAGE SECTION.
       01  N PIC 9 BASED.
       01  TWO PIC 9 VALUE 2.
       01  FS PIC XX.
       01  A PIC X(9) VALUE "Axxyyzzww".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       H-P.
           DISPLAY "HANDLED " FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "??" TO FS
           WRITE FILE F FROM A
           DISPLAY "AFTER " FS
           SET ADDRESS OF N TO ADDRESS OF TWO
           WRITE FILE F FROM A
           DISPLAY "NEXT " FS
           CLOSE F
           SET ADDRESS OF N TO NULL
           MOVE "??" TO FS
           SORT S ON ASCENDING KEY SR
               INPUT PROCEDURE IS P-S GIVING F
           DISPLAY "SORTED " FS
           STOP RUN.
       P-S SECTION.
       P-P.
           MOVE A TO SR
           RELEASE SR.
