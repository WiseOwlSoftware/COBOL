      *>--- conformance-case
      *> id: goto-in-when-common
      *> rules: [SR-14.9.17.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: goto-in-when-common-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.17.3 SR3: "A GO TO statement shall not be
      *> specified in a WHEN phrase of an exception-checking PERFORM
      *> statement." The marked statement is in the WHEN COMMON
      *> phrase. Fails if only the WHEN phrases with an exception-name
      *> and the WHEN OTHER phrase are looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTWCOM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
           WHEN EC-I-O
               CONTINUE
           WHEN COMMON EXCEPTION
<<             GO TO DONE
           END-PERFORM.
       DONE.
           DISPLAY "END"
           STOP RUN.
