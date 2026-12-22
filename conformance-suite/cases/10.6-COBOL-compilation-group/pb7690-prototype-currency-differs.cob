      *>--- conformance-case
      *> id: pb7690-prototype-currency-differs
      *> rules: [SR-10.6.2-2, 2002-SR-10.5.2-2, 2014-SR-10.6.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7690. ISO/IEC 1989:2023 10.6.2 SR2 (10.5.2 SR2 of
      *> 2002): "the signatures of these two compilation units shall be
      *> the same." 8.13 lists what a signature holds;
      *> "any currency symbols and their corresponding currency
      *> strings" are one. Both define the symbol U, as two strings.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7690C IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       PROCEDURE DIVISION USING A.
       END PROGRAM PB7690C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7690C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EU" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       PROCEDURE DIVISION USING A.
       P1.
           EXIT PROGRAM.
       END PROGRAM PB7690C.
