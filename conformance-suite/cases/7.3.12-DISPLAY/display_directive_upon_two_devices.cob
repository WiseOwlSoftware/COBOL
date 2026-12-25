      *>--- conformance-case
      *> id: display_directive_upon_two_devices
      *> rules: [FMT-7.3.12.2]
      *> accept: {from: 2023}
      *> portable: unverified
      *> source-format: fixed
      *>---
      *> NOT PORTABLE: the names of the compile-time devices are the
      *> implementor's (§2023:A.1 item 54). WiseOwl COBOL has CONSOLE
      *> and SYSERR.
      *> §2023:7.3.12.2: the UPON phrase names one device or more, with
      *> LISTING or without. The directives write at compile time and
      *> add nothing to the output of the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISPDEV.
       PROCEDURE DIVISION.
       >>DISPLAY "ONE DEVICE" UPON SYSERR
       >>DISPLAY "TWO DEVICES" UPON CONSOLE SYSERR
       >>DISPLAY "LISTING TOO" UPON CONSOLE SYSERR LISTING
           DISPLAY "DONE"
           STOP RUN.
