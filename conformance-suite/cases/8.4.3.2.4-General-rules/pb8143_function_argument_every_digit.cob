      *>--- conformance-case
      *> id: pb8143_function_argument_every_digit
      *> rules: [GR-8.4.3.2.4-2, DOC-A.1-123]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8143 - the arguments of a function "are evaluated
      *> individually in the order specified in the list of arguments,
      *> from left to right" (§2023:8.4.3.2.4 GR2), so an argument
      *> before a user-defined function that changes its operand is
      *> held, with every digit native arithmetic gives it
      *> (DOC-A.1-123). PB8143Z sets D to zeros and T to 1 and returns
      *> 7.
      *>   A  SUM (2 ** 128 - 1, 7) modulo 1000000007
      *>   B  SUM (T * T * T, 7), 54 digits, modulo 1000000007
      *> A 38-digit item cuts both.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8143Z.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D IS EXTERNAL PIC 1(128).
       01 T IS EXTERNAL PIC 9(18).
       LINKAGE SECTION.
       01 Y PIC 9.
       PROCEDURE DIVISION RETURNING Y.
       MAIN.
           MOVE ALL B"0" TO D.
           MOVE 1 TO T.
           MOVE 7 TO Y.
           GOBACK.
       END FUNCTION PB8143Z.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8143F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8143Z.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D IS EXTERNAL PIC 1(128).
       01 T IS EXTERNAL PIC 9(18).
       01 M PIC 9(12).
       01 M-E PIC Z(11)9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL B"1" TO D.
           COMPUTE M = FUNCTION MOD (FUNCTION SUM (
               FUNCTION INTEGER-OF-BOOLEAN (D) FUNCTION PB8143Z)
               1000000007).
           MOVE M TO M-E.
           DISPLAY "A " M-E.
           MOVE 999999999999999999 TO T.
           COMPUTE M = FUNCTION MOD (FUNCTION SUM (
               T * T * T FUNCTION PB8143Z)
               1000000007).
           MOVE M TO M-E.
           DISPLAY "B " M-E.
           STOP RUN.
       END PROGRAM PB8143F.
