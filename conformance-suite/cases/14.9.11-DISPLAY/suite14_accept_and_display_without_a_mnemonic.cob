      *>--- conformance-case
      *> id: suite14_accept_and_display_without_a_mnemonic
      *> rules: [GR-14.9.11.4-1, FMT-14.9.11.2, 2002-FMT-14.8.1.1]
      *> accept: {from: 2002}
      *> stdin: suite14_accept_and_display_without_a_mnemonic.in
      *> source-format: fixed
      *>---
      *> The control of the cases whose FROM or UPON phrase names a
      *> word that is declared nowhere: ACCEPT and DISPLAY without the
      *> phrases, on the standard input and display devices.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLNOMNE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "NONE".
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT X
           DISPLAY X
           STOP RUN.
