*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: standard-binary-sqrt-2002
*> rules: [RV-15.84.4-3]
*> portable: unverified
*>---
      *> The OTHER leg of the same clause, asserted separately: at --std 2002 the mode does
      *> not EXIST yet (STANDARD-BINARY was introduced by COBOL-2014), so the introduction
      *> gate COBOL0900 is what must fire -- not the 4.2.6 non-support screen. Two
      *> different obligations; collapsing them would let a regression in either hide
      *> behind the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SBSQRT2002.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 9(4)V9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION SQRT(2).
           DISPLAY R.
           STOP RUN.
*>--- test
*> id: standard-binary-sqrt-2014
*> rules: [RV-15.84.4-3]
*> portable: unverified
*>---
      *> D-A (owner protocol 2026-08-30): ARITHMETIC IS STANDARD-BINARY is DECLINED.
      *> Annex A.3 item 2 makes the clause processor-dependent, and ISO 4.2.6 gives the
      *> implementor the discretion not to claim support plus the duty to warn at compile
      *> time and to document the absence. WiseOwl COBOL's warning mechanism is the hard
      *> COBOL0806 (docs/CONFORMANCE.md 1 explains why an error rather than a warning).
      *> This case NAMES the function whose returned value 15.x defines in terms of the
      *> arithmetic mode, so the decline is proven on the path the inventory row is about
      *> and not merely on the clause in isolation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SBSQRT2014.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC 9(4)V9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION SQRT(2).
           DISPLAY R.
           STOP RUN.
