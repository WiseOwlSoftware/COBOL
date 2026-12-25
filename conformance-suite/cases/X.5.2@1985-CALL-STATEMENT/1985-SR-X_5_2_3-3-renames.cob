      *>--- conformance-case
      *> id: 1985-SR-X_5_2_3-3-renames
      *> rules: [1985-SR-X.5.2.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-X_5_2_3-3-renames-ok
      *> source-format: fixed
      *>---
      *> §1985:X.5.2.3 SR3: each USING operand shall be a data item of
      *> the file, working-storage, communication or linkage section, of
      *> level 01 or 77 or elementary. W66G is a level 66 item and with
      *> THROUGH a group (§1985:VI.5.11.4 GR1). The control passes WA,
      *> an elementary item. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALREN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  WA PIC X(2) VALUE "AB".
           05  WB PIC X(2) VALUE "CD".
       66  W66G RENAMES WA THRU WB.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "CALRENS" USING W66G.
           STOP RUN.
       END PROGRAM CALREN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALRENS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(2).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "IN".
           EXIT PROGRAM.
       END PROGRAM CALRENS.
