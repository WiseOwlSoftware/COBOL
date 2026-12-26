      *>--- conformance-case
      *> id: local-names-of-subordinate-items-85
      *> rules: [1985-GR-X.4.3.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.4.3.1 p1: "a level 01 data description entry within the
      *> Working-Storage Section or File Section determines whether the
      *> data record and its subordinate data items have local names or
      *> global names."
      *> A and B are subordinate to a record with the GLOBAL clause in
      *> the outer program SNLO. In the middle program SNLM, A is
      *> subordinate to a record of the Working-Storage Section and B to
      *> one of the File Section, neither with the GLOBAL clause, so
      *> both names are local to SNLM. The inner program SNLI declares
      *> nothing: its A and B are the global ones, OUT-A and OUT-B
      *> (§1985:X.1.3.8.2 GR3b). In SNLM they are its own, MID-A and
      *> MID-B. A compiler that takes only the level 01 names as local
      *> shows MID-A and MID-B for SNLI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNLO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GO-REC GLOBAL.
           05  A PIC X(5) VALUE "OUT-A".
           05  B PIC X(5) VALUE "OUT-B".
       PROCEDURE DIVISION.
       P-O.
           CALL "SNLM".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNLM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FM ASSIGN TO "SNLM.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FM.
       01  FM-REC.
           05  B PIC X(5).
       WORKING-STORAGE SECTION.
       01  WM-REC.
           05  A PIC X(5) VALUE "MID-A".
       PROCEDURE DIVISION.
       P-M.
           OPEN OUTPUT FM.
           MOVE "MID-B" TO B.
           DISPLAY "M " A " " B.
           CALL "SNLI".
           CLOSE FM.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNLI.
       PROCEDURE DIVISION.
       P-I.
           DISPLAY "I " A " " B.
           EXIT PROGRAM.
       END PROGRAM SNLI.
       END PROGRAM SNLM.
       END PROGRAM SNLO.
