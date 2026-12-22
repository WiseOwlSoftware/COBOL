      *>--- conformance-case
      *> id: pb7690-prototype-raising-differs
      *> rules: [SR-10.6.2-2, 2002-SR-10.5.2-2, 2014-SR-10.6.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7690. ISO/IEC 1989:2023 10.6.2 SR2 (10.5.2 SR2 of
      *> 2002): "the signatures of these two compilation units shall be
      *> the same." 8.13 lists what a signature holds;
      *> "the exceptions that may be raised by the runtime element" is
      *> one. The prototype has a RAISING phrase, the definition none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7690R IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       PROCEDURE DIVISION USING A RAISING EC-USER-ONE.
       END PROGRAM PB7690R.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7690R.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       PROCEDURE DIVISION USING A.
       P1.
           EXIT PROGRAM.
       END PROGRAM PB7690R.
