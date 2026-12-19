      *>--- conformance-case
      *> id: pb5577-default-contained-local
      *> rules: [SR-13.18.17.3-2, GR-13.18.17.4-1, GR-13.18.17.4-2, GR-13.18.18.4-6, GR-13.18.27.4-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A GLOBAL record's DEFAULT clause names D, a local item of the
      *> program that declares the record: legal, since the DEFAULT clause
      *> has no global-name rule (ISO §2002:13.16.16.2 has SR1 and SR2
      *> only; the DESTINATION clause's SR3 governs identifier-1 of that
      *> clause alone, and G-OUT is global). The contained program
      *> validates R (§2023:13.18.27.4 GR2): A holds a space, invalid on
      *> format for a numeric item, so its default is D's value, 5
      *> (§2023:13.18.17.4 GR1, GR2), which moves to G-OUT
      *> (§2023:13.18.18.4 GR6). kb/Work PB5577 review R2-1: the clause's
      *> D was looked up in the contained program, COBOL1639.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577LO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 A PIC 9 DEFAULT D DESTINATION G-OUT.
       01 D PIC 9 VALUE 5.
       01 G-OUT PIC 9 VALUE 0 GLOBAL.
       01  G-OUT-E PIC X.
       PROCEDURE DIVISION.
           CALL "PB5577LI"
           MOVE G-OUT TO G-OUT-E
           DISPLAY "OUTER " G-OUT-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577LI.
       PROCEDURE DIVISION.
           MOVE SPACES TO R
           VALIDATE R
           GOBACK.
       END PROGRAM PB5577LI.
       END PROGRAM PB5577LO.
