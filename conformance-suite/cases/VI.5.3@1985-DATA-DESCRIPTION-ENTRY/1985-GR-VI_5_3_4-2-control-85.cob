      *>--- conformance-case
      *> id: 1985-GR-VI_5_3_4-2-control-85
      *> rules: [1985-GR-VI.5.3.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.3.4 GR2: "The condition-name entries for a
      *> particular conditional variable must immediately follow the
      *> entry describing the item with which the condition-name is
      *> associated. A condition-name can be associated with any data
      *> description entry which contains a level-number except the
      *> following:" a. another condition-name; b. a level 66 item; c. a
      *> group containing items with descriptions including JUSTIFIED,
      *> SYNCHRONIZED, or USAGE (other than USAGE IS DISPLAY); d. an
      *> index data item. Here the condition-names follow the entries of
      *> an elementary item and of a group without those clauses.
      *> Derivation: X1 holds A, so X1-IS-A is true; the group G holds
      *> "OK", so G-IS-OK is true and G-IS-NO is false.
      *> The control of the tests 1985-GR-VI_5_3_4-2-*-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2COND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  X1 PIC X VALUE "A".
               88  X1-IS-A VALUE "A".
           05  X2 PIC X VALUE "B".
       66  RN RENAMES X1 THRU X2.
       01  G.
           88  G-IS-OK VALUE "OK".
           88  G-IS-NO VALUE "NO".
           05  G1 PIC X VALUE "O".
           05  G2 PIC X VALUE "K".
       01  IXI USAGE IS INDEX.
       01  G-J.
           05  J1 PIC X(2) JUSTIFIED RIGHT.
       01  G-S.
           05  S1 PIC X(2) SYNCHRONIZED.
       01  G-U.
           05  U1 PIC 9(4) COMP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X1-IS-A DISPLAY "X1 IS A" ELSE DISPLAY "X1 IS NOT A".
           IF G-IS-OK DISPLAY "G IS OK" ELSE DISPLAY "G IS NOT OK".
           IF G-IS-NO DISPLAY "G IS NO" ELSE DISPLAY "G IS NOT NO".
           DISPLAY RN.
           STOP RUN.
