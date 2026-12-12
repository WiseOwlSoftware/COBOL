*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: constant-from-compilation-variable
*> rules: [SR-13.10.3-8]
*> portable: unverified
*>---
*> ISO 1989:2023 13.10.3 SR8 - "Compilation-variable-name-1 shall be a compilation-variable-name for which the
*> defined condition is currently true": no >>DEFINE MYVAR precedes the entry, so FROM MYVAR is refused
*> (kb/Work PB1368; this case used to pin the 0899 staging of the whole FROM form).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGKC09.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT FROM MYVAR.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: constant-dup-mismatch
*> rules: [SR-13.10.3-9]
*> portable: unverified
*>---
*> ISO 1989:2023 13.10.3 SR9 - a duplicated constant-name shall carry the SAME specification as the
*> prior entry (COBOL1547).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGKC07.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 42.
01 K CONSTANT AS 43.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb1230-constant-dup-same-value
*> rules: [SR-13.10.3-9]
*> portable: unverified
*>---
*> kb/Work PB1230. ISO 1989:2023 13.10.3 SR9: "If constant-name-1
*> duplicates another constant-name, the specification of
*> arithmetic-expression-1, literal-1, data-name-1, data-name-2, or
*> compilation-variable-name-1 shall be the same as specified in the
*> other constant-name". The literal 5 and the expression 2 + 3 denote
*> one value but are two specifications; before PB1230 the check
*> compared the folded values and this program compiled (COBOL1547).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB1230.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 5.
01 K CONSTANT AS 2 + 3.
PROCEDURE DIVISION.
MAIN.
    DISPLAY K
    STOP RUN.
*>--- test
*> id: pb1225_constant_optional_words
*> rules: [SR-13.10.3-9, FMT-13.10.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1225 - IS, AS and OF are OPTIONAL words of the constant entry (ISO 13.10, 2002). The printed
      *> 13.10.2 general format underlines 1/01, CONSTANT, GLOBAL, BYTE-LENGTH, LENGTH and FROM only, and 5.2.3:
      *> optional words are "shown in uppercase and not underlined in general formats". Each entry below omits
      *> one or more of them and means what its full spelling means:
      *>   K  = 8     CONSTANT 8            (literal-1, 13.10.4 GR1)
      *>   K2 = AB    CONSTANT "AB"         (literal-1, GR1/GR2)
      *>   K3 = 7     CONSTANT LENGTH W     (LENGTH OF data-name-2, GR6; W is PIC X(7))
      *>   K3 again   CONSTANT AS LENGTH OF W - 13.10.3 SR9: a duplicated constant-name carries the same
      *>              specification, and OF is no part of data-name-2's specification
      *>   K4 = 7     CONSTANT IS GLOBAL LENGTH OF W
      *>   K5 = 7     CONSTANT BYTE-LENGTH W (BYTE-LENGTH OF data-name-1, GR5)
      *>   K6 = 5     CONSTANT GLOBAL 2 + 3 (arithmetic-expression-1, GR4)
      *> The negative half: negative/pb1225-constant-without-as-at-85 (the entry is a 2002 introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1225OPTW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT 8.
       01 K2 CONSTANT "AB".
       01 W PIC X(7).
       01 K3 CONSTANT LENGTH W.
       01 K3 CONSTANT AS LENGTH OF W.
       01 K4 CONSTANT IS GLOBAL LENGTH OF W.
       01 K5 CONSTANT BYTE-LENGTH W.
       01 K6 CONSTANT GLOBAL 2 + 3.
       PROCEDURE DIVISION.
           DISPLAY "K=" K " K2=" K2 " K3=" K3 " K4=" K4 " K5=" K5
               " K6=" K6
           GOBACK.
END PROGRAM PB1225OPTW.
*>--- test
*> id: pb3429-constant-qualified-operand
*> rules: [SR-7.3.6.2-1, SR-13.10.3-7]
*> portable: unverified
*>---
*> ISO 1989:2023 7.3.6.2 SR1b (cite.py --check 7.3.6.2 "fixed-point numeric literals" -> OK): every operand of a
*> compile-time arithmetic expression shall be a fixed-point numeric literal, and 13.10.3 SR7 (cite.py --check
*> 13.10.3 "all of the operands shall be literals" -> OK) holds a constant entry's operands to literals.
*> FOO OF X is a qualified data reference to a storage item, neither (kb/Work PB3429). The refusal
*> QUOTES the operand as the programmer wrote it, `FOO OF X`, never the run-together token text `FOOOFX`.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3429N01.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X.
   05 FOO PIC 9.
01 C CONSTANT AS FOO OF X.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
