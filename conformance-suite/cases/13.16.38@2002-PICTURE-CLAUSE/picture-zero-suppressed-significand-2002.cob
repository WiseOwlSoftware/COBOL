      *>--- conformance-case
      *> id: picture-zero-suppressed-significand-2002
      *> rules: [2002-GR-13.16.38.3-12]
      *> flag: {kind: syntax, at: [2002], why: "the character-string of
      *>    the PICTURE clause shows it"}
      *> control: picture-zero-suppressed-significand-2002-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR12: "Neither floating insertion editing nor
      *> zero suppression with replacement shall be specified for the
      *> significand." The significand of the character-string is ZZ9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICZSIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC ZZ9E+99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
