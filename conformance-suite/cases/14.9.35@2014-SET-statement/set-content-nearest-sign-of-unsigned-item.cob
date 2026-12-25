      *>--- conformance-case
      *> id: set-content-nearest-sign-of-unsigned-item
      *> rules: [2014-SR-14.9.35.2-31]
      *> flag: {kind: syntax, at: [2014]}
      *> control: set-content-nearest-sign-of-unsigned-item-control
      *> source-format: fixed
      *>---
      *> §2014:14.9.35.2 SR31 a): "If identifier-14 describes an unsigned
      *> numeric item, the SIGN phrase shall not be specified." The rule
      *> holds for NEAREST-TO-ZERO as for FARTHEST-FROM-ZERO, which
      *> set-content-sign-of-unsigned-item writes. The 2023 text has no
      *> such sentence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETNUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U PIC 999.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET CONTENT OF U TO NEAREST-TO-ZERO SIGN POSITIVE
           DISPLAY "DONE".
           STOP RUN.
