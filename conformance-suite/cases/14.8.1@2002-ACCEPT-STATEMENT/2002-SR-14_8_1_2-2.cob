      *>--- conformance-case
      *> id: 2002-SR-14_8_1_2-2
      *> rules: [2002-SR-14.8.1.2-2, 2002-GR-8.3.1.1.1.16-p1]
      *> accept: [2002]
      *> stdin: 2002-SR-14_8_1_2-2.in
      *> source-format: fixed
      *>---
      *> §2002:14.8.1.2 SR2: "Mnemonic-name-1 shall be specified in
      *> the SPECIAL-NAMES paragraph of the environment division and
      *> shall be associated with a hardware device."
      *> DEV is the mnemonic-name of the device that ACCEPT without
      *> the FROM phrase reads. The first line is taken without the
      *> phrase and the second with it, so the second value is the
      *> second line. A program refused, or a mnemonic-name that names
      *> another device, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCMNEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-ACCEPT-DEVICE IS DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-1 PIC X(5) VALUE "NONE".
       01  WS-2 PIC X(5) VALUE "NONE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT WS-1
           ACCEPT WS-2 FROM DEV
           DISPLAY WS-1
           DISPLAY WS-2
           STOP RUN.
