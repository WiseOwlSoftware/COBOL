      *>--- conformance-case
      *> id: suite14-display-function-pointer
      *> rules: [2014-SR-14.9.10.2-1, SR-14.9.11.3-1,
      *>    2014-GR-8.5.2-T3.8, GR-8.5.2.1-T2.9]
      *> flag: {kind: syntax, at: {from: 2014},
      *>    why: "the class of FP follows from its USAGE clause"}
      *> control: suite14_display_function_pointer_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.10.2 SR1: "Identifier-1 shall not reference a data
      *> item of class object or class pointer." §2023:14.9.11.3 SR1
      *> adds the class message-tag.
      *> A function-pointer is of class pointer (§2014:8.5.2, Table 3).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. W14DSPF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(3).
       01 L-R PIC 9(3).
       PROCEDURE DIVISION USING L-A RETURNING L-R.
           COMPUTE L-R = L-A + 1
           GOBACK.
       END FUNCTION W14DSPF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WAB4382E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION W14DSPF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X  PIC X(3) VALUE "ABC".
       01 FP USAGE FUNCTION-POINTER TO W14DSPF.
       PROCEDURE DIVISION.
       MAIN-P.
           SET FP TO ADDRESS OF FUNCTION W14DSPF
           DISPLAY "TRANSLATED"
           STOP RUN.
       NOT-REACHED.
<<         DISPLAY FP
           STOP RUN.
       END PROGRAM WAB4382E.
