      *>--- conformance-case
      *> id: pb7690-prototype-decimal-point-differs
      *> rules: [SR-10.6.2-2, 2002-SR-10.5.2-2, 2014-SR-10.6.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7690. ISO/IEC 1989:2023 10.6.2 SR2 (10.5.2 SR2 of
      *> 2002): "the signatures of these two compilation units shall be
      *> the same." 8.13 lists what a signature holds;
      *> "whether the DECIMAL-POINT IS COMMA clause is specified" is
      *> one. The definition has the clause, the prototype does not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7690D IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       PROCEDURE DIVISION USING A.
       END PROGRAM PB7690D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7690D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       PROCEDURE DIVISION USING A.
       P1.
           EXIT PROGRAM.
       END PROGRAM PB7690D.
