*>--- conformance-case
*> id: pb1445-value-double-sign
*> rules: [SR-8.3.3.3.2-2, 2014-SR-8.3.1.2.2.1-2,
*>    2002-SR-8.3.1.2.2.1-2]
*> source-format: free
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1445-value-double-sign-control
*>---
      *> TWO SIGN CHARACTERS ON A VALUE LITERAL (kb/Work PB1445).
      *> ISO/IEC 1989:2023 §2023:8.3.3.3.2 SR2: "A literal shall not contain more than one sign
      *> character." Every VALUE format writes literal-n (§2023:13.18.63.2) and admits no
      *> arithmetic expression, so `--5` is no literal. Until PB1445 the VALUE reader
      *> stripped any number of signs and this reached the C# backend as a decrement
      *> operator (CS1059, exit 70); now COBOL2155 names the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1445DS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC S9 VALUE --5.  *> <<
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
