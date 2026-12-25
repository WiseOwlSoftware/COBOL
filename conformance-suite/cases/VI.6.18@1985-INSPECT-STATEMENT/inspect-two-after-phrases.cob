      *>--- conformance-case
      *> id: inspect-two-after-phrases
      *> rules: [1985-SR-VI.6.18.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: inspect-two-after-phrases-control
      *>---
      *> The leg of §1985:VI.6.18.3 SR4: two AFTER phrases for one ALL
      *> operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPTWOA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(6) VALUE "ABABAB".
       01 C1 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT Y TALLYING C1 FOR ALL "A" AFTER "B" AFTER "X".
           DISPLAY "OK".
           STOP RUN.
