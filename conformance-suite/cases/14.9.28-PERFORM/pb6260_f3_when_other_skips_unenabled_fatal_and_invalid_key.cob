*>--- conformance-case
*> id: pb6260_f3_when_other_skips_unenabled_fatal_and_invalid_key
*> rules: [GR-14.9.28.4-14, GR-14.9.28.4-17, GR-14.6.13.1.6-T13.57]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: fatal I-O status 35 legs: continuing (leg 2) or terminating (leg 4) after a fatal I-O status is implementor-determined (§2023:14.6.13.1.3 GR8).
      *> kb/Work PB6260 (review R1-1) - the sibling arms of pb6260_f3_when_other_skips_unenabled_io: an
      *> INVALID KEY status (23) and a permanent-error status (35) whose checking is NOT enabled are never offered
      *> to the WHEN phrases of an exception-checking PERFORM, WHEN OTHER included, here with NO USE declarative.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  §2023:14.6.13.1.1 - "if checking for an exception that occurs is not enabled, no exception condition is
      *>    raised": nothing is raised, so no WHEN phrase runs and execution continues after the END-PERFORM.
      *>  §2023:14.9.28.4 GR14 - a WHEN phrase's own exception-name is implicitly enabled for imperative-statement-1
      *>    ("an implicit TURN directive ... is assumed"); WHEN OTHER processes only "those exception conditions
      *>    that are enabled at the point at which they are detected".
      *>  §2023:14.9.28.4 GR17 - a raised condition associated with a WHEN phrase runs that phrase's statement.
      *>
      *>  LEG 1: READ of a missing relative key ends with status 23 (EC-I-O-INVALID-KEY). Only EC-I-O-AT-END is
      *>    enabled (implicitly, by its WHEN), so nothing is raised: "AFTER-1 23".
      *>  LEG 2: OPEN INPUT of a file that does not exist ends with status 35 (EC-I-O-PERMANENT-ERROR). Only
      *>    EC-I-O-INVALID-KEY is enabled (by its WHEN), so nothing is raised: "AFTER-2 35".
      *>  LEG 3 (control): EC-I-O-INVALID-KEY enabled by >>TURN; the leg-1 READ raises it and WHEN OTHER selects
      *>    it: "OTHER-3", then "AFTER-3 23".
      *>  LEG 4 (control): EC-I-O-PERMANENT-ERROR enabled by >>TURN; the leg-2 OPEN raises it and WHEN OTHER
      *>    selects it: "OTHER-4". The condition is FATAL, so after the WHEN statement the run unit ends
      *>    abnormally (§2023:14.6.13.1.3 GR4: "Execution of the last imperative statement is terminated
      *>    abnormally"); "AFTER-4" is never displayed. This leg is last for that reason.
      *>
      *> WHY EACH LEG CAN FAIL: legs 1 and 2 display OTHER-1 / OTHER-2 if the frame is offered a condition that
      *> is not enabled; legs 3 and 4 lose OTHER-3 / OTHER-4 if enabling is ignored by the frame.
      *>
      *> EDITIONS: 2023 only - the exception-checking PERFORM is a 2023 facility; the edition gate is
      *> pb6260-f3-when-other-unenabled-io-below-2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6260FIK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb6260fik.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS RLF-ST.
           SELECT NF ASSIGN TO "pb6260fik-absent.dat"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS NF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RLF-REC PIC X(4).
       FD NF.
       01 NF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RLF-ST PIC XX.
       01 NF-ST PIC XX.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       M-SEED.
           OPEN OUTPUT RLF
           MOVE 1 TO RK
           MOVE "AAAA" TO RLF-REC
           WRITE RLF-REC
           CLOSE RLF.
       M-1.
           OPEN INPUT RLF
           MOVE 5 TO RK
           PERFORM
               READ RLF
           WHEN EC-I-O-AT-END FILE RLF
               DISPLAY "AE-1"
           WHEN OTHER
               DISPLAY "OTHER-1"
           END-PERFORM
           DISPLAY "AFTER-1 " RLF-ST
           CLOSE RLF.
       M-2.
           PERFORM
               OPEN INPUT NF
           WHEN EC-I-O-INVALID-KEY FILE NF
               DISPLAY "IK-2"
           WHEN OTHER
               DISPLAY "OTHER-2"
           END-PERFORM
           DISPLAY "AFTER-2 " NF-ST.
       M-3.
           OPEN INPUT RLF
           MOVE 5 TO RK
           >>TURN EC-I-O-INVALID-KEY CHECKING ON
           PERFORM
               READ RLF
           WHEN EC-I-O-AT-END FILE RLF
               DISPLAY "AE-3"
           WHEN OTHER
               DISPLAY "OTHER-3"
           END-PERFORM
           DISPLAY "AFTER-3 " RLF-ST
           CLOSE RLF.
       M-4.
           >>TURN EC-I-O-PERMANENT-ERROR CHECKING ON
           PERFORM
               OPEN INPUT NF
           WHEN EC-I-O-AT-END FILE NF
               DISPLAY "AE-4"
           WHEN OTHER
               DISPLAY "OTHER-4"
           END-PERFORM
           DISPLAY "AFTER-4 " NF-ST
           STOP RUN.
