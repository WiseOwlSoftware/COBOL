      *>--- conformance-case
      *> id: pb8340_push_or_pop_of_source_in_a_false_path
      *> rules: [GR-7.3.20.4-1, GR-7.3.22.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 step 1: "SOURCE FORMAT directives in the false path shall
      *> be processed to correctly interpret input lines."
      *> A PUSH or POP of the directive decides the format of the lines after
      *> it as the directive itself does, so it is processed there too: the
      *> PUSH in the first false path saves fixed form for the POP after it,
      *> the PUSH, SOURCE FORMAT and POP in the second leave fixed form as it
      *> was, and the POP in the third, a WHEN phrase inside a false IF,
      *> restores the fixed form saved before it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8340A.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF 1 = 2
       >>PUSH SOURCE
       >>END-IF
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE 1"
>>POP SOURCE
      * A comment line of fixed form.
000100     DISPLAY "FIXED 1"
       >>IF 1 = 2
       >>PUSH SOURCE
       >>SOURCE FORMAT IS FREE
DISPLAY "OMITTED"
>>POP SOURCE
       >>END-IF
      * A comment line of fixed form.
000200     DISPLAY "FIXED 2"
       >>PUSH SOURCE
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE 2"
>>IF 1 = 2
>>EVALUATE 1
>>WHEN 1
>>POP SOURCE
       >>END-EVALUATE
       >>END-IF
      * A comment line of fixed form.
000300     DISPLAY "FIXED 3"
           STOP RUN.
