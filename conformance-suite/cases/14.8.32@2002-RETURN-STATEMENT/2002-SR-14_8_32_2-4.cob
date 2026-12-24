      *>--- conformance-case
      *> id: 2002-SR-14_8_32_2-4
      *> rules: [2002-SR-14.8.32.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.32.2 SR4: "If identifier-1 is a strongly-typed
      *> group item, there shall be exactly one record area
      *> subordinate to the SD for file-name-1. This record area
      *> shall be a strongly-typed group item of the same type as
      *> identifier-1." The sort file's one record and the INTO item
      *> are of the strong type T, so the RETURN is accepted and
      *> moves the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETSTRG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "retstrg.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SF-R TYPE T.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 T-K PIC X(2).
          05 T-D PIC X(4).
       01 W-R TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           SORT SF ON ASCENDING KEY T-K OF SF-R
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           STOP RUN.
       IN-P.
           MOVE "BB" TO T-K OF SF-R
           MOVE "last" TO T-D OF SF-R
           RELEASE SF-R
           MOVE "AA" TO T-K OF SF-R
           MOVE "frst" TO T-D OF SF-R
           RELEASE SF-R.
       OUT-P.
           RETURN SF INTO W-R AT END DISPLAY "NO RECORD" END-RETURN
           DISPLAY T-K OF W-R " " T-D OF W-R
           RETURN SF INTO W-R AT END DISPLAY "NO RECORD" END-RETURN
           DISPLAY T-K OF W-R " " T-D OF W-R.
