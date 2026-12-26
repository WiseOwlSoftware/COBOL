      *>--- conformance-case
      *> id: padding-item-in-the-linkage-section-85
      *> rules: [1985-SR-VII.2.7.3-3]
      *> accept: [85]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.7.3 SR3: "Data-name-1 must be defined in the Data
      *> Division as a one-character data item of the category
      *> alphanumeric and must not be defined in the Communication
      *> Section, the File Section, or the Report Section." LK-PAD is
      *> an item of the Linkage Section, which is none of the three.
      *> The record that is written is read back: padding characters
      *> are no part of a record. Fails if the clause takes an item of
      *> the Working-Storage Section alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203PADL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-PAD PIC X VALUE "*".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "M1203PADS" USING W-PAD.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203PADS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m12padl.dat"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS LK-PAD.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(5).
       LINKAGE SECTION.
       01  LK-PAD PIC X.
       PROCEDURE DIVISION USING LK-PAD.
       SUB-P.
           OPEN OUTPUT F.
           MOVE "HELLO" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "F EMPTY" END-READ.
           DISPLAY "[" F-REC "]".
           CLOSE F.
           DISPLAY "PAD " LK-PAD.
           EXIT PROGRAM.
       END PROGRAM M1203PADS.
       END PROGRAM M1203PADL.
