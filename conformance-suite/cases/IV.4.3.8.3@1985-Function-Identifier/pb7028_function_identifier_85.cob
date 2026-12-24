      *>--- conformance-case
      *> id: pb7028_function_identifier_85
      *> rules: [1985-FMT-IV.4.3.8.3.2, 1985-GR-IV.4.3.4-p3,
      *>    1985-SR-IV.4.3.8.3.3-4]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:IV.4.3.4 p3 (cite.py: OK): "An
      *> alphanumeric function is always represented in the standard
      *> data format. The size of an alphanumeric function in standard
      *> data format characters is determined by the definition of the
      *> function. The implementor specifies the representation of
      *> integer and numeric functions, and this representation need
      *> not be the standard data format. Integer and numeric
      *> functions may be used only in arithmetic expressions. An
      *> integer or numeric function represents the value resulting
      *> from the evaluation of the function without the restriction
      *> on composite of operands and/or receiving data items."
      *> §1985:IV.4.3.8.3.3 SR4 (cite.py: OK): "A function-identifier
      *> which references an integer or numeric function may be used
      *> only in an arithmetic expression."
      *> The program shows the alphanumeric function REVERSE as an
      *> alphanumeric item (its size, that of its argument, is the
      *> definition's), uses the integer functions INTEGER, MOD and
      *> LENGTH and the numeric function SUM only in arithmetic
      *> expressions (a COMPUTE and the operands of relation
      *> conditions), and compares a sum, 60 + 70 = 130, with a value
      *> that no two-digit item could hold.
      *> Derivation: A: REVERSE ("ABC") is CBA. B: INTEGER (2.7), the
      *> greatest integer not greater than the argument, is 2 and MOD
      *> (10 4) is 2, so the COMPUTE gives 4. C: INTEGER (2.7) = 2 is
      *> true. D: SUM (60 70) is 130, and 130 = 130 is true although
      *> 130 does not fit a PIC 99 item (no restriction of receiving
      *> data items). E: UPPER-CASE ("abcd") has 4 characters, LENGTH
      *> is 4.
      *> How it can fail: a compiler that truncates a function value
      *> to two digits, takes the integer function as an item of the
      *> standard data format, or sizes the alphanumeric result
      *> wrongly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028FNI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 99.
       01  ED PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A " FUNCTION REVERSE ("ABC").
           COMPUTE N = FUNCTION INTEGER (2.7) + FUNCTION MOD (10 4).
           MOVE N TO ED.
           DISPLAY "B " ED.
           IF FUNCTION INTEGER (2.7) = 2 DISPLAY "C EQ".
           IF FUNCTION SUM (60 70) = 130 DISPLAY "D EQ".
           COMPUTE N = FUNCTION LENGTH (FUNCTION UPPER-CASE ("abcd")).
           MOVE N TO ED.
           DISPLAY "E " ED.
           STOP RUN.
