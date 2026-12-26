      *>--- conformance-case
      *> id: 2014-SR-13_16_2-9-2
      *> rules: [2014-SR-13.16.2-9, SR-13.16.3-9]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_16_2-9-2-control
      *> source-format: fixed
      *>---
      *> §2014:13.16.2 SR9 (§2023:13.16.3 SR9): "The PICTURE clause may
      *> be omitted for an elementary item when an alphanumeric,
      *> boolean, or national literal that is not a zero-length literal
      *> is specified in the data-item format of the VALUE clause." The
      *> national literal of A has length zero. A compiler that checks
      *> the length of alphanumeric literals only fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9ZN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A VALUE N"".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
