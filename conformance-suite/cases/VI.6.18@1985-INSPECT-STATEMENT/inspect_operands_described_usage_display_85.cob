      *>--- conformance-case
      *> id: inspect_operands_described_usage_display_85
      *> rules: [1985-SR-VI.6.18.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.3 SR2: "Identifier-3, ... , identifier-n must
      *> reference an elementary item described, implicitly or
      *> explicitly, as USAGE IS DISPLAY." A, B and Q are described
      *> explicitly as USAGE IS DISPLAY.
      *> X is ABAB: one A stands after the first B; each A becomes Q;
      *> then CONVERTING makes each Q an A again.
      *> Fails if an operand with a USAGE clause is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSOPUD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X USAGE IS DISPLAY VALUE "A".
       01  B PIC X USAGE IS DISPLAY VALUE "B".
       01  Q PIC X USAGE IS DISPLAY VALUE "Q".
       01  X PIC X(4) VALUE "ABAB".
       01  N PIC 9 VALUE 0.
       01  NX PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT X TALLYING N FOR ALL A AFTER INITIAL B.
           MOVE N TO NX.
           DISPLAY NX.
           INSPECT X REPLACING ALL A BY Q.
           DISPLAY X.
           INSPECT X CONVERTING Q TO A.
           DISPLAY X.
           STOP RUN.
