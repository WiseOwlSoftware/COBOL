      *>--- conformance-case
      *> id: inspect-computational-item-tallying-replacing
      *> rules: [1985-SR-VI.6.18.3-1, 2002-SR-14.8.21.2-1,
      *>    2014-SR-14.9.21.2-1, SR-14.9.22.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-operand-usage-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.3 SR1, §2002:14.8.21.2 SR1, §2014:14.9.21.2 SR1
      *> and §2023:14.9.22.3 SR1 stand under ALL FORMATS: identifier-1
      *> is a group or an elementary item described as usage display
      *> (from 2002 also national). In the marked statement, of format
      *> 3, it is of usage computational.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSUSE02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D-G.
           05  D PIC 9(4) VALUE 1213.
       01  DB PIC 9(4) USAGE COMP VALUE 1213.
       01  X PIC X(4) VALUE "A1B1".
       01  DI PIC 9 VALUE 1.
       01  CO PIC 9 USAGE COMP VALUE 1.
       01  N PIC 9 VALUE 0.
       01  M PIC 9 VALUE 0.
       01  K PIC 9 VALUE 0.
       01  NE PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT D REPLACING ALL "1" BY "2".
           DISPLAY D-G.
           MOVE 1213 TO D.
<<         INSPECT DB TALLYING N FOR ALL "1" REPLACING ALL "1" BY "2"
           MOVE N TO NE.
           DISPLAY D-G " " NE.
           MOVE 1213 TO D.
           INSPECT D CONVERTING "1" TO "2".
           DISPLAY D-G.
           INSPECT X TALLYING M FOR CHARACTERS BEFORE INITIAL DI.
           MOVE M TO NE.
           DISPLAY NE.
           INSPECT X REPLACING ALL "1" BY "3" AFTER INITIAL DI.
           DISPLAY X.
           INSPECT X REPLACING ALL DI BY "4".
           DISPLAY X.
           INSPECT X REPLACING ALL "A" BY DI.
           DISPLAY X.
           INSPECT X TALLYING K FOR ALL "B" REPLACING ALL "B" BY DI.
           MOVE K TO NE.
           DISPLAY X " " NE.
           INSPECT X CONVERTING DI TO "5".
           DISPLAY X.
           STOP RUN.
