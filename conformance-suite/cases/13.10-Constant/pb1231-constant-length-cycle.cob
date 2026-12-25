*>--- conformance-case
*> id: pb1231-constant-length-cycle
*> rules: [2002-SR-13.9.2-4, 2014-SR-13.10.2-4, SR-13.10.3-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1231-constant-length-cycle-ok
*> source-format: free
*>---
      *> kb/Work PB1231 - 13.10.3 SR4: "The length of data-name-1 or data-name-2 shall not be dependent, directly
      *> or indirectly, upon the value of constant-name-1". W is described after K, which is legal by itself, but
      *> W's own PICTURE repetition is K, so the length K measures depends on K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1231LCY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS LENGTH OF W.  *> <<
       01 W PIC X(K).
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
