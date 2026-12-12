*>--- conformance-case
*> id: pb6260_f3_when_other_skips_unenabled_io
*> rules: [GR-14.9.28.4-14, GR-14.9.28.4-17]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6260 - an input-output condition whose checking is NOT enabled is never offered to the WHEN
      *> phrases of an exception-checking PERFORM, WHEN OTHER included; it reaches only the USE declaratives.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  §2023:14.6.13.1.1 - "if checking for an exception that occurs is not enabled, no exception condition is
      *>    raised": a condition that is not raised cannot be selected by any WHEN phrase.
      *>  §2023:14.9.28.4 GR14 - "only those exception conditions that are enabled at the point at which they are
      *>    detected are processed by the WHEN OTHER phrase".
      *>  §2023:14.9.28.4 GR17 - an imperative-statement-2 runs when "an exception condition associated with a WHEN
      *>    phrase is raised"; a raised condition's WHEN preempts the USE declarative, so a WHEN that selects
      *>    nothing leaves the USE declarative to run (§2023:14.9.49.4 GR6, status 10 is an unsuccessful completion).
      *>
      *>  LEG A: only EC-I-O-INVALID-KEY is enabled. READ past end of file ends with status 10, which is
      *>    EC-I-O-AT-END (§2023:9.1.13.1); its checking is not enabled, so nothing is raised, no WHEN (WHEN OTHER
      *>    too) runs, and the USE declarative runs: "DECL-F 10".
      *>  LEG B: EC-I-O-AT-END is now enabled. The same READ raises it; WHEN OTHER selects it (it is enabled), the
      *>    USE declarative is ignored (GR17): "OTHER-B".
      *>  LEG C: same, with WHEN EC-I-O-AT-END FILE F: "WHEN-ATEND-C", no USE.
      *>
      *> WHY EACH LEG CAN FAIL: A fails if the frame is offered a non-enabled condition (OTHER-A is displayed and
      *> DECL-F is skipped); B fails if enabling is ignored by the frame (nothing selected, DECL-F displayed); C
      *> fails if a specific WHEN no longer matches an enabled condition.
      *>
      *> EDITIONS: 2023 only - the exception-checking PERFORM is a 2023 facility; the edition gate is
      *> pb6260-f3-when-other-unenabled-io-below-2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6260UNEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb6260unen.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-F SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D-F-P.
           DISPLAY "DECL-F " F-ST.
       END DECLARATIVES.
       MAIN SECTION.
       M-SEED.
           OPEN OUTPUT F
           CLOSE F.
       M-A.
           OPEN INPUT F
           >>TURN EC-I-O-INVALID-KEY CHECKING ON
           PERFORM
               READ F
           WHEN EC-I-O-INVALID-KEY FILE F
               DISPLAY "IK-A"
           WHEN OTHER
               DISPLAY "OTHER-A"
           END-PERFORM
           CLOSE F.
       M-B.
           OPEN INPUT F
           >>TURN EC-I-O-AT-END CHECKING ON
           PERFORM
               READ F
           WHEN EC-I-O-INVALID-KEY FILE F
               DISPLAY "IK-B"
           WHEN OTHER
               DISPLAY "OTHER-B"
           END-PERFORM
           CLOSE F.
       M-C.
           OPEN INPUT F
           PERFORM
               READ F
           WHEN EC-I-O-AT-END FILE F
               DISPLAY "WHEN-ATEND-C"
           END-PERFORM
           CLOSE F.
           STOP RUN.
