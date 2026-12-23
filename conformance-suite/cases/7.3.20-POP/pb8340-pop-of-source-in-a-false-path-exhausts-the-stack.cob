      *>--- conformance-case
      *> id: pb8340-pop-of-source-in-a-false-path-exhausts-the-stack
      *> rules: [GR-7.3.20.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 step 1: "SOURCE FORMAT directives in the false path shall
      *> be processed to correctly interpret input lines."
      *> The POP in the false path is processed and restores the one state
      *> saved. The POP after it finds "the state was restored by a successful
      *> POP directive" (§2023:7.3.20.4 GR2): it is unsuccessful, the text goes on
      *> in free form, and the compiler warns, COBOL2297.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8340C.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>PUSH SOURCE
       >>IF 1 = 2
       >>POP SOURCE
       >>END-IF
       >>SOURCE FORMAT IS FREE
>>POP SOURCE
DISPLAY "STILL FREE"
STOP RUN.
