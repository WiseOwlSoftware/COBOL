      *>--- conformance-case
      *> id: l1m7-program-address-receiving
      *> rules: [SR-8.4.3.13.3-4, 2014-SR-8.4.2.13.2-4,
      *>    2002-SR-8.4.2.12.2-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: l1m7-program-address-receiving-control
      *>---
      *> ISO §2023:8.4.3.13.3 SR4 — a program-address-identifier (ADDRESS OF
      *> PROGRAM literal-1) written as the RECEIVING operand of SET
      *> (program-pointer-assignment format).
      *> Rule: "This identifier format shall not be specified as a
      *> receiving operand."
      *> cite.py: OK  §2023:8.4.3.13.3 SR4  (Syntax rules)
      *> §2023:14.9.39.4 GR16: "The address identified by identifier-8 is
      *> stored in each data item referenced by identifier-7" — so in
      *> SET identifier-7 TO identifier-8 the operand after SET is the
      *> receiving operand.
      *> cite.py: OK  §2023:14.9.39.4 GR16  (General rules)
      *> The first SET is the legal direction (the program-address-
      *> identifier is the SENDER; literal-1 "L1M7PAS" is alphanumeric
      *> and non-empty, §2023:8.4.3.13.3 SR2).  The second SET writes the
      *> same identifier as the receiver, which only SR4 forbids.  Every
      *> SET receiving list parses the program-address-identifier
      *> (kb/Work PB1551), so the receiving chokepoint refuses it by SR4
      *> (COBOL3979); it used to be a syntax error (COBOL0201).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7PAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO ADDRESS OF PROGRAM "L1M7PAS"
<<         SET ADDRESS OF PROGRAM "L1M7PAS" TO PP
           STOP RUN.
       END PROGRAM L1M7PAR.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7PAS.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM L1M7PAS.
