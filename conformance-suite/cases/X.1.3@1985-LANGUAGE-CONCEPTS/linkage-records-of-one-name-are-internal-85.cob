      *>--- conformance-case
      *> id: linkage-records-of-one-name-are-internal-85
      *> rules: [1985-GR-X.1.3.4-p8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.1.3.4 p8: "described in the Linkage, Communication, and
      *> Report Sections of a program are always considered to be
      *> internal to the program describing that data"
      *> TLKA and TLKB, compiled separately, describe the same
      *> record-name LK in their Linkage Sections. TLKA receives W1
      *> (FIRST) and calls TLKB with an item of its own; TLKB stores
      *> CHNGD in its LK. The LK of TLKA is still W1.
      *> A compiler that keeps one LK for the run unit prints CHNGD for
      *> TLKA's LK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TLKM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(5) VALUE "FIRST".
       PROCEDURE DIVISION.
       P-1.
           CALL "TLKA" USING W1.
           STOP RUN.
       END PROGRAM TLKM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TLKA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W2 PIC X(5) VALUE "SECND".
       LINKAGE SECTION.
       01  LK PIC X(5).
       PROCEDURE DIVISION USING LK.
       P-1.
           CALL "TLKB" USING W2.
           DISPLAY "A LK=" LK.
           DISPLAY "A W2=" W2.
           EXIT PROGRAM.
       END PROGRAM TLKA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TLKB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK PIC X(5).
       PROCEDURE DIVISION USING LK.
       P-1.
           DISPLAY "B LK=" LK.
           MOVE "CHNGD" TO LK.
           EXIT PROGRAM.
       END PROGRAM TLKB.
