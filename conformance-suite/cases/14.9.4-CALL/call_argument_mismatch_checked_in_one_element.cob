      *>--- conformance-case
      *> id: call_argument_mismatch_checked_in_one_element
      *> rules: [2002-GR-14.8.4.3-3, 2014-GR-14.9.4.3-3, GR-14.9.4.4-3,
      *>    GR-14.6.13.3-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: what an unchecked violation does is the
      *> implementor's (§2023:14.6.13.1.3 GR8); that the called
      *> program runs in CALL 2 and CALL 3 is WiseOwl COBOL's
      *> determination (docs/conformance/3/D-FATAL-UNCHECKED.md).
      *> §2023:14.9.4.4 GR3 d): if a violation of the conformance rules
      *> is detected, "the EC-PROGRAM-ARG-MISMATCH exception condition
      *> is set to exist if checking for it is enabled in both the
      *> activated program and activating runtime element"
      *> (§2014:14.9.4.3 GR3 d), §2002:14.8.4.3 GR3 d)). Without the
      *> condition GR3 g) applies (f) in 2014 and 2002): the program
      *> "is made available for execution and control is transferred to
      *> the called program". The argument has four characters and each
      *> formal parameter two; the called programs do not reference it.
      *> CALL 1: both elements check, so the condition exists and the
      *> program is not called. CALL 2: only the calling program
      *> checks. CALL 3: only the called program checks. Fails if one
      *> element that checks is enough (EXC 2, EXC 3), or if the
      *> condition is not found (RAN B, NOT EXC 1).
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMOEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CMOEB" USING W
               ON EXCEPTION DISPLAY "EXC 1"
               NOT ON EXCEPTION DISPLAY "NOT EXC 1"
           END-CALL
           CALL "CMOEA" USING W
               ON EXCEPTION DISPLAY "EXC 2"
               NOT ON EXCEPTION DISPLAY "NOT EXC 2"
           END-CALL
           CALL "CMOEC"
           STOP RUN.
       END PROGRAM CMOEM.
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMOEA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(2).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "RAN A"
           GOBACK.
       END PROGRAM CMOEA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMOEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       S-P.
           CALL "CMOEB" USING W
               ON EXCEPTION DISPLAY "EXC 3"
               NOT ON EXCEPTION DISPLAY "NOT EXC 3"
           END-CALL
           GOBACK.
       END PROGRAM CMOEC.
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMOEB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(2).
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "RAN B"
           GOBACK.
       END PROGRAM CMOEB.
