      *>--- conformance-case
      *> id: replace-places-no-space-of-its-own-85
      *> rules: [1985-GR-XII.3.4-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.3.4 GR10: "additional spaces may be introduced only
      *> between text words where there already exists a space"
      *> The text words (4) stand between AB and C without a space.
      *> Pseudo-text-2 ==== holds none, so AB and C become the one word
      *> ABC: XYZ. The words (5) are replaced by a space, so AB and C
      *> stay two: AC. A compiler that puts a space around a replacement
      *> shows AC twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLNOSPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AB   PIC X VALUE "A".
       01  C    PIC X VALUE "C".
       01  ABC  PIC XXX VALUE "XYZ".
       PROCEDURE DIVISION.
           REPLACE ==(4)== BY ====
                   ==(5)== BY == ==.
       M-P.
           DISPLAY AB(4)C.
           DISPLAY AB(5)C.
           STOP RUN.
