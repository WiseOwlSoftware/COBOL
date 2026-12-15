      *>--- conformance-case
      *> id: pb7030_accept_from_mnemonic_85
      *> rules: [1985-SR-VI.6.5.3-1]
      *> accept: [85]
      *> source-format: fixed
      *> stdin: pb7030_accept_from_mnemonic_85.in
      *> portable: unverified
      *>---
      *> kb/Work PB7142: NOT PORTABLE. It ACCEPTs FROM a mnemonic-name
      *>   of SYSIN, an implementor-name (§1985:C.2 item 12), and that
      *>   mnemonic-name "must be associated with a hardware device"
      *>   (§1985:C.2 item 28).
      *> §1985:VI.6.5.3 SR1 - a mnemonic-name in format 1 is named in
      *> SPECIAL-NAMES and associated with a hardware device: SYSIN IS
      *> IN-DEV makes IN-DEV the standard input device (implementor-
      *> defined, docs/conformance/7/DOC-A.1-2.md), so ACCEPT X FROM
      *> IN-DEV reads the first line (L1) and ACCEPT Y FROM IN-DEV the
      *> second (L2). Each line is one record, padded with spaces to the
      *> device's transfer size (docs/conformance/7/DOC-A.1-5.md), and
      *> the item receives its leftmost 6 characters by §1985:VI.6.5.4
      *> GR4b, so the unused positions are spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030G1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSIN IS IN-DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(6) VALUE "ZZZZZZ".
       01  Y PIC X(6) VALUE "YYYYYY".
       PROCEDURE DIVISION.
       P1.
           ACCEPT X FROM IN-DEV.
           DISPLAY "L1[" X "]".
           ACCEPT Y FROM IN-DEV.
           DISPLAY "L2[" Y "]".
           STOP RUN.
