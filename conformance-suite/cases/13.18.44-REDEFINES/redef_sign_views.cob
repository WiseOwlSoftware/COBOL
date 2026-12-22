      *>--- conformance-case
      *> id: redef_sign_views
      *> rules: [GR-13.18.44.4-2, 2014-FMT-8.8.4.1.3.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.44.4 GR2 - "the data-name associated with any of
      *>   those data description entries may be used to reference
      *>   that storage area". An unsigned view of the storage of a
      *>   signed view is therefore a view of the characters the
      *>   signed MOVE wrote, sign included.
      *> §2023:8.8.4.4.4 GR3n.1.a - NUMERIC is true for a display
      *>   item "if the presence or absence of an operational sign
      *>   in the content of the data item referenced by
      *>   identifier-1 is in agreement with the data description of
      *>   identifier-1". After MOVE -3 TO FS the operational sign is
      *>   present in the position FA shares, and FA is unsigned, so
      *>   FA is NOT NUMERIC. The pair FA/FS and the pair GA/GS (with
      *>   a third, alphanumeric view GX) must answer alike: the
      *>   answer is fixed by the characters, never by whether
      *>   another view exists. After MOVE "0003" TO GX no sign is
      *>   present and GA is NUMERIC with GS = 3. Each leg fails if a
      *>   pair of views is served by one typed field that ignores
      *>   the sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFSIGN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FA PIC 9(4) VALUE 0.
       01 FS REDEFINES FA PIC S9(4).
       01 GA PIC 9(4) VALUE 0.
       01 GS REDEFINES GA PIC S9(4).
       01 GX REDEFINES GA PIC X(4).
       PROCEDURE DIVISION.
       P0.
           MOVE -3 TO FS.
           IF FA NUMERIC DISPLAY "FA NUMERIC"
              ELSE DISPLAY "FA NOT NUMERIC".
           IF FS = -3 DISPLAY "FS IS -3" ELSE DISPLAY "FS NOT -3".
           MOVE -3 TO GS.
           IF GA NUMERIC DISPLAY "GA NUMERIC"
              ELSE DISPLAY "GA NOT NUMERIC".
           IF GS = -3 DISPLAY "GS IS -3" ELSE DISPLAY "GS NOT -3".
           MOVE "0003" TO GX.
           IF GA NUMERIC DISPLAY "GA NUMERIC" ELSE
              DISPLAY "GA NOT NUMERIC".
           IF GS = 3 DISPLAY "GS IS 3" ELSE DISPLAY "GS NOT 3".
           STOP RUN.
