      *>--- conformance-case
      *> id: pb5924-linkage-77-subdivided-85
      *> rules: [1985-SR-X.4.1.2-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-linkage-77-subdivided-85-control
      *>---
      *> §1985:X.4.1.2 p1: "must be grouped into records according to
      *> the rules for formation of record descriptions"
      *> LK-B1 is subordinate to the level 77 entry LK-B, which is no
      *> record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LK77M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           CALL "LK77S" USING W-B.
           STOP RUN.
       END PROGRAM LK77M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LK77S.
       DATA DIVISION.
       LINKAGE SECTION.
       77  LK-B PIC X(4).
<<         05  LK-B1 PIC X(4).
       PROCEDURE DIVISION USING LK-B.
       P2.
           DISPLAY LK-B.
           EXIT PROGRAM.
       END PROGRAM LK77S.
