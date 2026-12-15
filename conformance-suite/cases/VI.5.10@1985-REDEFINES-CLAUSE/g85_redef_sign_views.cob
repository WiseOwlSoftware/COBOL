      *>--- conformance-case
      *> id: g85_redef_sign_views
      *> rules: [1985-GR-VI.5.10.4-2]
      *> accept: [85, 2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The expected output reads a
      *> signed item whose SIGN clause is absent or not SEPARATE: "the
      *> implementor will define the position and representation of the
      *> operational sign" (§1985:VI.5.12.4 GR4), so what a DISPLAY, a
      *> REDEFINES view or a byte copy shows of it is the
      *> implementor's. No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> §1985:VI.5.10.4 GR2 - "the data-name associated with any of
      *>   those data description entries can be used to reference
      *>   that character position". An unsigned view of the storage
      *>   of a signed view is therefore a view of the characters
      *>   the signed MOVE wrote, sign included.
      *> §1985:VI.6.3.1.2 - an unsigned numeric item is numeric
      *>   "only if the content is numeric and an operational sign
      *>   is not present". After MOVE -3 TO FS the operational
      *>   sign is present in the position FA shares, so FA is NOT
      *>   NUMERIC. The pair FA/FS and the pair GA/GS (with a third,
      *>   alphanumeric view GX) must answer alike: the answer is
      *>   fixed by the characters, never by whether another view
      *>   exists. After MOVE "0003" TO GX no sign is present and
      *>   GA is NUMERIC with GS = 3. Each leg fails if a pair of
      *>   views is served by one typed field that ignores the sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFSIGN.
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
