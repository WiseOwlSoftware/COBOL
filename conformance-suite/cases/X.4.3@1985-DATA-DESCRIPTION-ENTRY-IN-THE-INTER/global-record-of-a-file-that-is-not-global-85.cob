      *>--- conformance-case
      *> id: global-record-of-a-file-that-is-not-global-85
      *> rules: [1985-GR-X.4.3.1-p1, 1985-SR-X.4.6.3-1,
      *>    1985-GR-X.1.3.3-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.4.3.1: "a level 01 data description entry within the
      *> Working-Storage Section or File Section determines whether the
      *> data record and its subordinate data items have local names or
      *> global names".
      *> The file description entry of GF has no GLOBAL clause; the
      *> level 01 entry of its record has one. The contained program
      *> reads the item GF-B of the record that the containing program
      *> has read, and changes it; the containing program shows the
      *> change.
      *> Fails if the record gets its global name from the file
      *> description entry alone: GF-B is then not a name of GRFIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRFOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GF ASSIGN TO "GRFOUT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  GF.
       01  GF-REC IS GLOBAL.
           05  GF-A PIC X(3).
           05  GF-B PIC X(3).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT GF.
           MOVE "ONETWO" TO GF-REC.
           WRITE GF-REC.
           CLOSE GF.
           OPEN INPUT GF.
           READ GF AT END DISPLAY "END".
           CALL "GRFIN".
           DISPLAY GF-REC.
           CLOSE GF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRFIN.
       PROCEDURE DIVISION.
       P2.
           DISPLAY "IN " GF-B.
           MOVE "SIX" TO GF-B.
           EXIT PROGRAM.
       END PROGRAM GRFIN.
       END PROGRAM GRFOUT.
