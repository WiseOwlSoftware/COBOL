      *>--- conformance-case
      *> id: divide-a-nonnumeric-literal-by
      *> rules: [SR-14.9.12.3-3, 2014-SR-14.9.11.2-3,
      *>    2002-SR-14.8.11.2-3, 1985-SR-VI.6.11.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: divide-by-a-nonnumeric-literal-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.12.3 SR3: "Literal-1 and literal-2 shall be numeric
      *> literals." (The 2014 and 2002 DIVIDE statements state the
      *> same.) §1985:VI.6.11.3 SR2: "Each literal must be a numeric
      *> literal." The dividend of the marked statement, before BY, is
      *> not numeric. Fails if only the literals of DIVIDE ... INTO, or
      *> only the operand after BY, are checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIVBYL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Q PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         DIVIDE "8" BY 2 GIVING Q.
           DISPLAY Q.
           STOP RUN.
