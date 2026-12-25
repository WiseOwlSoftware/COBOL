      *>--- conformance-case
      *> id: suite14_device_mnemonic_in_display
      *> rules: [SR-12.3.7.3-7, 2014-SR-12.3.6.2-7, 2002-SR-12.2.6.2-7,
      *>    SR-14.9.11.3-2, FMT-14.9.11.2, 2014-SR-14.9.10.2-2,
      *>    2002-SR-14.8.10.2-2, GR-8.3.2.3.5-p1, GR-8.3.2.2.16-p1,
      *>    2014-GR-8.3.1.1.2.4-p1, 2002-GR-8.3.1.1.2.4-p1,
      *>    2014-FMT-14.9.10.1, 2002-FMT-14.8.10.1,
      *>    2014-GR-8.3.1.1.1.16-p1, 2014-GR-8.3.1.1.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.3.6.2 SR7: "Mnemonic-name-3 may be specified only in
      *> the ACCEPT and DISPLAY statements." DISPLAY UPON the
      *> mnemonic-name of the standard display device writes where
      *> DISPLAY without the phrase does.
      *> §2014:8.3.1.1.1 p2 lists the types of user-defined words. DEV
      *> is a mnemonic-name: the program declares and uses it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLDEVDI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-DISPLAY-DEVICE IS DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "NONE".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X UPON DEV
           DISPLAY "UPON NONE"
           STOP RUN.
