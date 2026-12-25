      *>--- conformance-case
      *> id: select-when-in-the-communication-section-ok
      *> rules: [2002-SR-13.16.49.2-1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of select-when-in-the-communication-section:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWCOMSEC-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C PIC X VALUE "A".
           88  C-A VALUE "A".
       COMMUNICATION SECTION.
       CD  CDO FOR OUTPUT.
       01  CDR.
           05  CDR-X PIC X(23).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
