      *>--- conformance-case
      *> id: sync-side-against-sign-side
      *> rules: [GR-13.18.55.4-7, 2014-GR-13.18.55.3-6,
      *>    2002-GR-13.16.53.3-6, 1985-GR-VI.5.13.4-6]
      *> accept: {from: 85}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:13.18.55.4 GR7 (§1985:VI.5.13.4 GR6, §2002:13.16.53.3 GR6
      *> and §2014:13.18.55.3 GR6): "If the data description of an item
      *> contains an operational sign and any form of the SYNCHRONIZED
      *> clause, the sign of the item appears in the sign position
      *> explicitly or implicitly specified by the SIGN clause."
      *> LEFT and RIGHT place the item, not its sign: with SYNC LEFT and
      *> SIGN TRAILING the sign is the last of the five characters, with
      *> SYNC RIGHT and SIGN LEADING the first. All five characters of
      *> each item are shown by reference modification.
      *> Fails if LEFT puts the separate sign at the left end of the
      *> item, or RIGHT at the right end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCSIDE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  FILLER PIC X VALUE "p".
           05  LT PIC S9(4) SIGN TRAILING SEPARATE SYNC LEFT.
           05  FILLER PIC X VALUE "p".
           05  RL PIC S9(4) SIGN LEADING SEPARATE SYNC RIGHT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -42 TO LT RL.
           DISPLAY "LEFT  TRAILING [" LT (1:5) "]".
           DISPLAY "RIGHT LEADING  [" RL (1:5) "]".
           STOP RUN.
