      *>--- conformance-case
      *> id: suite14_device_mnemonic_in_accept
      *> rules: [SR-12.3.7.3-7, 2014-SR-12.3.6.2-7, 2002-SR-12.2.6.2-7,
      *>    SR-14.9.1.3-2, 2014-SR-14.9.1.2-2, 2002-SR-14.8.1.2-2,
      *>    2002-FMT-14.8.1.1, GR-8.3.2.3.5-p1, GR-8.3.2.2.16-p1,
      *>    2014-GR-8.3.1.1.2.4-p1, 2002-GR-8.3.1.1.2.4-p1,
      *>    2014-GR-8.3.1.1.1.16-p1, 2014-FMT-14.9.1.1, FMT-14.9.1.2]
      *> accept: {from: 2002}
      *> stdin: suite14_device_mnemonic_in_accept.in
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR7: "Mnemonic-name-3 may be specified only in
      *> the ACCEPT and DISPLAY statements." ACCEPT FROM the
      *> mnemonic-name of the standard input device takes the line
      *> HELLO from the standard input.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLDEVAC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-ACCEPT-DEVICE IS DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "NONE".
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT X FROM DEV
           DISPLAY X
           STOP RUN.
