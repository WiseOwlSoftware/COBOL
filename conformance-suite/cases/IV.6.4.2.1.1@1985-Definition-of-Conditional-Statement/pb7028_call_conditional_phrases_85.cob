      *>--- conformance-case
      *> id: pb7028_call_conditional_phrases_85
      *> rules: [1985-GR-IV.6.4.2.1.1-8, 1985-GR-IV.6.4.2.1.1.1-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:IV.6.4.2.1.1 GR8 (cite.py: OK): "A
      *> CALL statement that specifies the ON OVERFLOW, ON EXCEPTION,
      *> or NOT ON EXCEPTION phrase." is a conditional statement, and
      *> §1985:IV.6.4.2.1.1.1 GR7 (cite.py: OK) "ON OVERFLOW, ON
      *> EXCEPTION, or NOT ON EXCEPTION phrase when specified within a
      *> CALL statement" is a conditional phrase. A CALL statement
      *> with such a phrase, ended by its explicit scope terminator
      *> END-CALL, is therefore a delimited scope statement and may
      *> stand wherever an imperative statement may.
      *> The program calls a program that is not in the run unit
      *> (which "cannot be made available for execution at that time",
      *> the case of §1985:X.5.2.4 GR3, cite.py: OK, whose action a
      *> is: "If the ON OVERFLOW or ON EXCEPTION phrase is specified
      *> in the CALL statement, control is transferred to
      *> imperative-statement-1."), again with the 85 form ON
      *> OVERFLOW, and then the contained program SUB, which is
      *> available. A statement with ON EXCEPTION takes it on failure
      *> and the NOT ON EXCEPTION phrase on success.
      *> Derivation: A: CALL "NOSUCHPG" cannot be completed, so ON
      *> EXCEPTION runs and the NOT ON EXCEPTION phrase does not: A
      *> EXC. B: ON OVERFLOW is the 85 spelling of the same phrase for
      *> an unavailable program: B OVF. C: the call of SUB completes,
      *> SUB shows SUB, then NOT ON EXCEPTION runs and ON EXCEPTION
      *> does not: C OK.
      *> How it can fail: a compiler that stops the run on the
      *> unavailable program, runs both phrases, or refuses the CALL
      *> with a conditional phrase inside an IF-less sentence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028CAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "NOSUCHPG"
               ON EXCEPTION DISPLAY "A EXC"
               NOT ON EXCEPTION DISPLAY "A OK"
           END-CALL.
           CALL "NOSUCHQ"
               ON OVERFLOW DISPLAY "B OVF"
           END-CALL.
           CALL "PB7028SUB"
               ON EXCEPTION DISPLAY "C EXC"
               NOT ON EXCEPTION DISPLAY "C OK"
           END-CALL.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028SUB.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB".
           EXIT PROGRAM.
       END PROGRAM PB7028SUB.
       END PROGRAM PB7028CAL.
