      *>--- conformance-case
      *> id: release-from-user-numeric-function
      *> rules: [2002-SR-14.8.30.2-2, 2014-SR-14.9.30.2-2,
      *>    SR-14.9.32.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: release-from-user-numeric-function-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.30.2 SR2 (§2014:14.9.30.2 SR2, §2023:14.9.32.3 SR2):
      *> "If identifier-1 is a function-identifier, it shall reference
      *> an alphanumeric or national function."
      *> A function-identifier names a user-defined function as well as
      *> an intrinsic one; this one is numeric.
      *> Fails if only the intrinsic functions are checked.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. M1031RFF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
       F-P.
           MOVE 142 TO RES
           GOBACK.
       END FUNCTION M1031RFF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031RF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION M1031RFF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "m1031rf.srt".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SF-REC.
          05 SF-K PIC 9.
          05 SF-D PIC X(2).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT SF ON ASCENDING KEY SF-K
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           STOP RUN.
       FEED SECTION.
       F1.
<<         RELEASE SF-REC FROM M1031RFF.
       DRAIN SECTION.
       D1.
           RETURN SF AT END DISPLAY "NO RECORD" END-RETURN
           DISPLAY SF-REC.
       END PROGRAM M1031RF.
