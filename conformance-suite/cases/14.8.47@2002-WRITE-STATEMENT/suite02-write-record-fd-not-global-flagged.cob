      *>--- conformance-case
      *> id: suite02-write-record-fd-not-global-flagged
      *> rules: [2002-SR-14.8.47.2-20]
      *> flag: {kind: syntax, at: [2002]}
      *> control: suite02-write-record-fd-not-global-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR20: "If record-name-1 is defined in a
      *> containing program and is referenced in a contained program,
      *> the file description entry for the file-name associated with
      *> record-name-1 shall contain a GLOBAL clause."
      *> The line whose sequence number area reads << is the one
      *> violation at 2002, the WRITE of a contained program that names
      *> the record of a file whose file description entry lacks the
      *> GLOBAL clause; it is legal at 85, where the same program is
      *> the 85 test of that rule. Its control suite02-write-record-fd-
      *> not-global-control is the program with the GLOBAL clause in
      *> the file description entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3GLF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "TW3GLF.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC IS GLOBAL PIC X(8).
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3GLFW.
       PROCEDURE DIVISION.
       WR.
<<         WRITE SREC.
           EXIT PROGRAM.
       END PROGRAM TW3GLFW.
       END PROGRAM TW3GLF.
