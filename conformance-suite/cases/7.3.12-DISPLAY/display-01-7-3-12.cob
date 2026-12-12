      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb807_display_directive_operands
      *> rules: [FMT-7.3.12.2, DOC-A.1-53]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB807 + PB1538 - ISO 7.3.12.2: the operands of the
      *> DISPLAY directive repeat - an arithmetic expression, a boolean
      *> expression, a literal, a compilation-variable-name or a
      *> PARAMETER phrase - and an optional UPON phrase follows. Every
      *> directive below is a legal operand list. The directive writes
      *> at compile time (DOC-A.1-53, not captured by this corpus) and
      *> adds nothing to the program output; the PARAMETER operand names
      *> an environment variable that is not set, so that directive
      *> transfers nothing (7.3.12.4 GR3) and compiles all the same.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB807A.
000300 >>DEFINE N AS 3
000400 >>DISPLAY "HELLO-COMPILE" 42 N
000500 >>DISPLAY B"1100" B-AND B"1010"
000600 >>DISPLAY 1 + 2 "AFTER"
000700 >>DISPLAY PARAMETER PB807_NOT_SET_IN_ANY_ENVIRONMENT
000800 >>DISPLAY "to listing" UPON LISTING
000900 >>DISPLAY "to stderr" UPON SYSERR
001000 >>DISPLAY "both" UPON CONSOLE LISTING
001100 PROCEDURE DIVISION.
001200     DISPLAY "DISPLAY-DIRECTIVE-RUN".
001300     GOBACK.
       END PROGRAM PB807A.
      *>--- test
      *> id: pb807-display-directive-upon-listing-twice
      *> rules: [FMT-7.3.12.2, DOC-A.1-54]
      *> portable: unverified
      *>---
      *> 7.3.12.2 + 5.2.6.4: the braces of the UPON group carry choice
      *> indicators - each alternative at most once - so LISTING cannot
      *> be written twice (kb/Work PB807).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB807L.
000300 PROCEDURE DIVISION.
000400 >>DISPLAY "X" UPON LISTING LISTING
000500     STOP RUN.
      *>--- test
      *> id: pb807-display-directive-upon-input-device
      *> rules: [GR-7.3.12.4-5, FMT-7.3.12.2, DOC-A.1-54]
      *> portable: unverified
      *>---
      *> 7.3.12.4 GR5 b): compile-time-device-1 is a device the
      *> implementor defines for receiving data; SYSIN is an input-only
      *> device-name, so data cannot be transferred to it (kb/Work PB807).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB807I.
000300 PROCEDURE DIVISION.
000400 >>DISPLAY "X" UPON SYSIN
000500     STOP RUN.
      *>--- test
      *> id: pb807-display-directive-junk-operand
      *> rules: [SR-7.3.12.3-2, FMT-7.3.12.2]
      *> portable: unverified
      *>---
      *> 7.3.12.2: the operand is an arithmetic expression, a boolean
      *> expression, a literal or a PARAMETER phrase; ")( 3 +" is none of
      *> the four, so it is refused (kb/Work PB807).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB807J.
000300 PROCEDURE DIVISION.
000400 >>DISPLAY )( 3 +
000500     STOP RUN.
