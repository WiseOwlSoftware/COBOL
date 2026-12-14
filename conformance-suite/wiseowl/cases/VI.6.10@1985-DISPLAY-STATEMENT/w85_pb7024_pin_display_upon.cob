      *>--- conformance-case
      *> id: w85_pb7024_pin_display_upon
      *> rules: [1985-SR-VI.6.10.3-1]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7024: NOT PORTABLE. The row is implementor-only:
      *> "Mnemonic-name-1 is associated with a hardware device in the
      *> SPECIAL-NAMES paragraph in the Environment Division."
      *> (§1985:VI.6.10.3 SR1), and the device is named by an
      *> implementor-name: "Implementor-name is a system-name; thus the
      *> formation of an implementor-name is defined by the implementor"
      *> (§1985:C.2 item 12). This test pins WiseOwl's own choice
      *> (docs/CONFORMANCE.md DOC-A.1-189): the device-names are
      *> CONSOLE, SYSIN, SYSOUT and SYSERR; CONSOLE and SYSOUT are the
      *> process standard output and SYSERR the standard error. A
      *> DISPLAY UPON a mnemonic-name of CONSOLE or of SYSOUT is a line
      *> of the expected output; the DISPLAY UPON the mnemonic-name of
      *> SYSERR goes to standard error and is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PDUP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CONSOLE IS CON-DEV
           SYSOUT IS OUT-DEV
           SYSERR IS ERR-DEV.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "UPON CONSOLE MNEMONIC" UPON CON-DEV.
           DISPLAY "UPON SYSERR MNEMONIC" UPON ERR-DEV.
           DISPLAY "UPON SYSOUT MNEMONIC" UPON OUT-DEV.
           STOP RUN.
