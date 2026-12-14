      *>--- conformance-case
      *> id: w85_pb7024_stop_forms
      *> rules: [1985-GR-VI.6.24.1-p1, 1985-FMT-VI.6.24.2,
      *>    1985-SR-VI.6.24.3-1, 1985-SR-VI.6.24.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.24.1 p1 - "The STOP statement causes a permanent or
      *> temporary suspension of the execution of the run unit"; the
      *> permanent arm, STOP RUN, ends the run unit (§1985:VI.6.24.4
      *> GR1), so B shows and the DISPLAY after STOP RUN never runs.
      *> §1985:VI.6.24.2 - STOP RUN and STOP literal-1, both arms.
      *> §1985:VI.6.24.3 SR1 - literal-1 must not be a figurative
      *> constant that begins with ALL: a nonnumeric literal and the
      *> figurative constant SPACE are legal. §1985:VI.6.24.3 SR3 - a
      *> numeric literal-1 must be an unsigned integer: 7 is legal.
      *> Each STOP literal-1 lies in a branch that never runs (X is 1),
      *> since what the operator sees and when the run unit resumes is
      *> the implementor's (§1985:VI.6.24.4 GR4): the legal forms are
      *> accepted and the run shows only A and B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85STOPF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A".
           IF X = 2
               STOP "SUSPENDED"
               STOP 7
               STOP SPACE.
           DISPLAY "B".
           STOP RUN.
       P2.
           DISPLAY "NOT REACHED".
           STOP RUN.
