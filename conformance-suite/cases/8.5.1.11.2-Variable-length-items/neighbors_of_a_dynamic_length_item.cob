      *>--- conformance-case
      *> id: neighbors_of_a_dynamic_length_item
      *> rules: [GR-8.5.1.11.2-p2, 2014-GR-8.5.1.8.1-p2]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.11.2 (§2014:8.5.1.8.1): "Dynamic-capacity tables
      *> and dynamic-length elementary items, however they might change
      *> during execution, do not in any way affect the addresses of
      *> their neighbors."
      *> A and B stand before and after the dynamic-length item D, and
      *> the contained program has them BY REFERENCE as LA and LB. It
      *> lets D grow from 1 to 47 characters and shrink again; LA and
      *> LB remain A and B (§2023:14.2.3 GR8).
      *> Fails if B moves when D changes its length: LB is then another
      *> place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DLNEIGH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GLOBAL.
           05  A PIC X(3) VALUE "PFX".
           05  D PIC X DYNAMIC LENGTH LIMIT IS 60 VALUE "x".
           05  B PIC X(3) VALUE "SFX".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "DLNEIGHI" USING BY REFERENCE A B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DLNEIGHI.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LA PIC X(3).
       01  LB PIC X(3).
       PROCEDURE DIVISION USING LA LB.
       MAIN-P.
           MOVE "a value that is much longer than the one before" TO D
           DISPLAY LA " " LB
           MOVE "NEW" TO LB
           MOVE "OLD" TO LA
           DISPLAY A " " B
           MOVE "z" TO D
           MOVE "END" TO LB
           DISPLAY A " " B
           EXIT PROGRAM.
       END PROGRAM DLNEIGHI.
       END PROGRAM DLNEIGH.
