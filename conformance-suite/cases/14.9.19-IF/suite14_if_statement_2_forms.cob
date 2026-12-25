      *>--- conformance-case
      *> id: suite14_if_statement_2_forms
      *> rules: [1985-SR-VI.6.16.3-1, 1985-GR-VI.6.16.4-3,
      *>    2002-SR-14.8.18.2-1, 2002-SR-14.8.18.2-2,
      *>    2014-SR-14.9.18.2-1, 2014-SR-14.9.18.2-2, SR-14.9.19.3-1,
      *>    SR-14.9.19.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.9.18.2 SR1: "Statement-1 and statement-2 represent
      *> either one or more imperative statements or a conditional
      *> statement optionally preceded by one or more imperative
      *> statements."
      *> §2014:14.9.18.2 SR2: "Any ELSE encountered is matched with the
      *> nearest preceding IF that either has not been already matched
      *> with an ELSE or has not been implicitly or explicitly
      *> terminated."
      *> In S1 to S4 statement-2 is one DISPLAY and then a conditional
      *> statement: an IF with its own ELSE (S1, S2), an ADD with ON
      *> SIZE ERROR (S3, S4). In S5 and S6 an IF nested in statement-2
      *> ends with END-IF, so that the DISPLAY after it belongs to the
      *> outer ELSE. In S7 the outer condition is true and none of
      *> statement-2 is executed.
      *> S1 to S7 have no END-IF of the outer IF. S8 and S9 have one:
      *> the ADD with ON SIZE ERROR follows a DISPLAY there too, and
      *> stands last before END-IF.
      *> The other editions state the same (§1985:VI.6.16.3 SR1,
      *> §2002:14.8.18.2, §2023:14.9.19.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WB21458A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X.
       01  B PIC X.
       01  N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "N" TO A
           MOVE "Y" TO B
           DISPLAY "S1"
           PERFORM NESTED-P
           MOVE "N" TO B
           DISPLAY "S2"
           PERFORM NESTED-P
           MOVE 9 TO N
           DISPLAY "S3"
           PERFORM SIZE-P
           MOVE 1 TO N
           DISPLAY "S4"
           PERFORM SIZE-P
           MOVE "Y" TO B
           DISPLAY "S5"
           PERFORM ENDED-P
           MOVE "N" TO B
           DISPLAY "S6"
           PERFORM ENDED-P
           MOVE "Y" TO A
           DISPLAY "S7"
           PERFORM NESTED-P
           MOVE "N" TO A
           MOVE 9 TO N
           DISPLAY "S8"
           PERFORM SCOPED-P
           MOVE 1 TO N
           DISPLAY "S9"
           PERFORM SCOPED-P
           STOP RUN.
       SCOPED-P.
           IF A = "Y"
               DISPLAY " A"
           ELSE
               DISPLAY " NOT A"
               ADD 1 TO N
                   ON SIZE ERROR
                       DISPLAY " SIZE"
           END-IF
           DISPLAY " AFTER".
       NESTED-P.
           IF A = "Y"
               DISPLAY " A"
           ELSE
               DISPLAY " NOT A"
               IF B = "Y"
                   DISPLAY " B"
               ELSE
                   DISPLAY " NOT B".
       SIZE-P.
           IF A = "Y"
               DISPLAY " A"
           ELSE
               DISPLAY " NOT A"
               ADD 1 TO N
                   ON SIZE ERROR
                       DISPLAY " SIZE".
       ENDED-P.
           IF A = "Y"
               DISPLAY " A"
           ELSE
               IF B = "Y"
                   DISPLAY " B"
               ELSE
                   DISPLAY " NOT B"
               END-IF
               DISPLAY " NOT A".
